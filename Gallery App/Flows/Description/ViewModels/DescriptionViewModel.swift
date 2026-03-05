//
//  DescriptionViewModel.swift
//  Gallery App
//
//  Created by Antony Razhnou on 2/24/26.
//

import Foundation
import Kingfisher

final class DescriptionViewModel: DescriptionViewModelProtocol {
    
    private let photosStore: PhotosStore
    private let likedStore: FavoritesStore
    
    private(set) var index: Int
    private var isLoading = false
    
    var onUpdate: ((DescriptionUpdate) -> Void)?
    var onStateChanged: ((DescriptionViewState) -> Void)?
    var onError: ((String, (() -> Void)?) -> Void)?
    var onClose: (() -> Void)? = nil
    
    init(photosStore: PhotosStore, likedStore: FavoritesStore, index: Int) {
        self.photosStore = photosStore
        self.likedStore = likedStore
        self.index = index
    }
    
    
    // MARK: - Private
    
    private func currentPhoto() -> Photo {
        photosStore.photo(at: index)
    }
    
    private func buildState() -> DescriptionViewState {
        let photo = currentPhoto()
        
        return DescriptionViewState(
            imageURL: photo.urls.regular,
            descriptionText: photo.description ?? "",
            isLiked: likedStore.isLiked(photo.id),
            ratio: CGFloat(photo.height) / CGFloat(photo.width),
            isLoading: isLoading
        )
    }
    
    private func emitState() {
        onStateChanged?(buildState())
    }
    
    private func canGoNext() -> Bool {
        index + 1 < photosStore.count
    }
    
    private func canGoPrev() -> Bool {
        index - 1 >= 0
    }
    
    
    // MARK: - Public
    
    func onAppear() {
        isLoading = true
        emitState()
    }
    
    
    func didTapLike() {
        let photo = currentPhoto()
        
        likedStore.toggle(photo: photo)
        
        emitState()
        onUpdate?(.reloadItem(index))
    }
    
    
    func didSwipeLeft() {
        
        photosStore.tryLoadNextIfNeeded(currentIndex: index)
        
        guard canGoNext() else { return }
        
        index += 1
        
        photosStore.tryLoadNextIfNeeded(currentIndex: index)
        
        prefetchNext()
        
        isLoading = true
        emitState()
    }
    
    
    func didSwipeRight() {
        
        guard canGoPrev() else { return }
        
        index -= 1
        
        prefetchNext()
        
        isLoading = true
        emitState()
    }
    
    
    func imageDidLoad() {
        isLoading = false
        emitState()
    }
    
    
    func imageFailed(_ error: KingfisherError) {
        isLoading = false
        
        onError?(
            error.userMessage,
            { [weak self] in self?.emitState() }
        )
    }
    
    
    private func prefetchNext() {
        guard canGoNext() else { return }
        
        let next = photosStore.photo(at: index + 1)
        
        guard let url = URL(string: next.urls.regular) else { return }
        
        ImagePrefetcher(urls: [url]).start()
    }
}
