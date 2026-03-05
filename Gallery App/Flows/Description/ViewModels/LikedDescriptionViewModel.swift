//
//  LikedDescriptionViewModel.swift
//  Gallery App
//
//  Created by Antony Razhnou on 3/4/26.
//

import Foundation
import Kingfisher

final class LikedDescriptionViewModel: DescriptionViewModelProtocol {
    
    private let photosStore: PhotosStore
    private let likedStore: FavoritesStore
    
    private var likedPhotos: [FavoritePhotoItem]
    private(set) var index: Int
    private var isLoading = false
    
    var onUpdate: ((DescriptionUpdate) -> Void)?
    var onStateChanged: ((DescriptionViewState) -> Void)?
    var onError: ((String, (() -> Void)?) -> Void)?
    
    var onClose: (() -> Void)?
    
    init(
        photosStore: PhotosStore,
        likedStore: FavoritesStore,
        photo: FavoritePhotoItem
    ) {
        self.photosStore = photosStore
        self.likedStore = likedStore
        
        self.likedPhotos = likedStore.allFavorites()
        
        self.index = likedPhotos.firstIndex { $0.photo.id == photo.photo.id } ?? 0
        self.index = min(max(self.index, 0), max(self.likedPhotos.count - 1, 0))
    }
    
    // MARK: - Private
    
    private func hasCurrent() -> Bool {
        return index >= 0 && index < likedPhotos.count
    }
    
    private func currentPhoto() -> Photo? {
        guard hasCurrent() else { return nil }
        return likedPhotos[index].photo
    }
    
    private func buildState() -> DescriptionViewState? {
        guard let photo = currentPhoto() else { return nil }
        
        let w = max(photo.width, 1)
        let ratio = CGFloat(photo.height) / CGFloat(w)
        
        return DescriptionViewState(
            imageURL: photo.urls.regular,
            descriptionText: photo.description ?? "",
            isLiked: likedStore.isLiked(photo.id),
            ratio: ratio,
            isLoading: isLoading
        )
    }
    
    private func emitState() {
        guard let state = buildState() else { return }
        onStateChanged?(state)
    }
    
    private func closeIfEmpty() {
        if likedPhotos.isEmpty {
            onClose?()
        }
    }
    
    private func reloadLiked() {
        likedPhotos = likedStore.allFavorites()
        if likedPhotos.isEmpty {
            closeIfEmpty()
            return
        }
        if index >= likedPhotos.count {
            index = likedPhotos.count - 1
        }
        if index < 0 { index = 0 }
    }
    
    // MARK: - Public
    
    func onAppear() {
        isLoading = true
        if likedPhotos.isEmpty {
            closeIfEmpty()
            return
        }
        emitState()
    }
    
    func didTapLike() {
        guard let photo = currentPhoto() else {
            onClose?()
            return
        }
        
        likedStore.toggle(photo: photo)
        onUpdate?(.reloadAll)
        reloadLiked()
        
        if likedPhotos.isEmpty { return }
        isLoading = true
        emitState()
    }
    
    func didSwipeLeft() {
        guard index + 1 < likedPhotos.count else { return }
        index += 1
        isLoading = true
        emitState()
    }
    
    func didSwipeRight() {
        guard index - 1 >= 0 else { return }
        index -= 1
        isLoading = true
        emitState()
    }
    
    func imageDidLoad() {
        guard !likedPhotos.isEmpty else { return }
        isLoading = false
        emitState()
    }
    
    func imageFailed(_ error: KingfisherError) {
        guard !likedPhotos.isEmpty else { return }
        isLoading = false
        onError?(error.userMessage, { [weak self] in self?.emitState() })
    }
}
