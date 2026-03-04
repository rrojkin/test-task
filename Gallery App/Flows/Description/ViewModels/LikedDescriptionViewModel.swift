//
//  LikedDescriptionViewModel.swift
//  Gallery App
//
//  Created by Antony Razhnou on 3/4/26.
//

import Foundation
import UIKit
import Kingfisher

final class LikedDescriptionViewModel: DescriptionViewModelProtocol {
    private let photosStore: PhotosStore
    private let likedStore: FavoritesStore
    internal var currentPhoto: Photo
    
    private var likedPhotos: [FavoritePhotoItem]
    private(set) var index: Int
    
//    var onLikeChanged: ((_ index: Int?) -> Void)?
    var onUpdate: ((DescriptionUpdate) -> Void)?
    
    init(photosStore: PhotosStore, likedStore: FavoritesStore, photo: FavoritePhotoItem) {
        self.photosStore = photosStore
        self.likedStore = likedStore
        self.currentPhoto = photo.photo
        
        self.likedPhotos = likedStore.allFavorites()
        self.index = self.likedPhotos.firstIndex(where: { $0.photo.id == photo.photo.id }) ?? 0
    }
    
    var ratio: CGFloat {
        CGFloat(currentPhoto.height) / CGFloat(currentPhoto.width)
    }
    
    var isLiked: Bool {
        likedStore.isLiked(currentPhoto.id)
    }
    
    private func canGoNext() -> Bool { index + 1 < likedPhotos.count }
    private func canGoPrev() -> Bool { index - 1 >= 0 }
    
    func goNext() -> Bool {
        guard canGoNext() else { return false }
        index += 1
        self.currentPhoto = self.likedPhotos[index].photo
        return true
    }
    
    func goPrev() -> Bool {
        guard canGoPrev() else { return false }
        index -= 1
        self.currentPhoto = self.likedPhotos[index].photo
        return true
    }
    
    func toggleLike() {
        likedStore.toggle(photo: currentPhoto)
        likedPhotos = likedStore.allFavorites()
        onUpdate?(.reloadAll)
    }
}
