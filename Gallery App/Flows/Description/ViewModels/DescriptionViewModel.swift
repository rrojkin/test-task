//
//  DescriptionViewModel.swift
//  Gallery App
//
//  Created by Antony Razhnou on 2/24/26.
//

import Foundation
import UIKit
import Kingfisher

final class DescriptionViewModel: DescriptionViewModelProtocol {
    private let photosStore: PhotosStore
    private let likedStore: CoreDataFavoritesStore
    private(set) var index: Int
    
    var updateCollectionCell: ((_ index: Int) -> Void)?
    
    init(photosStore: PhotosStore, likedStore: CoreDataFavoritesStore, index: Int) {
        self.photosStore = photosStore
        self.likedStore = likedStore
        self.index = index
    }
    
    var currentPhoto: Photo {
        photosStore.photo(at: index)
    }
    
    var ratio: CGFloat {
        CGFloat(currentPhoto.height) / CGFloat(currentPhoto.width)
    }
    
    var isLiked: Bool {
        likedStore.isLiked(currentPhoto.id)
    }
    
    private func canGoNext() -> Bool { index + 1 < photosStore.count }
    private func canGoPrev() -> Bool { index - 1 >= 0 }
    
    func goNext() -> Bool {
        photosStore.tryLoadNextIfNeeded(currentIndex: index)
        guard canGoNext() else { return false }
        
        index += 1
        photosStore.tryLoadNextIfNeeded(currentIndex: index)
        prefetchNext()
        return true
    }
    
    func goPrev() -> Bool {
        guard canGoPrev() else { return false }
        index -= 1
        prefetchNext()
        return true
    }
    
    func prefetchNext() {
        guard canGoNext() else { return }
        let next = photosStore.photo(at: index + 1)
        guard let url = URL(string: next.urls.regular) else { return }
        ImagePrefetcher(urls: [url]).start()
    }
    
    func toggleLike() {
        likedStore.toggle(photo: currentPhoto)
        updateCollectionCell?(index)
    }
}
