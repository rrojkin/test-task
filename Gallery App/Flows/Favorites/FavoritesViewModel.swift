//
//  FavoritesViewController.swift
//  Gallery App
//
//  Created by Antony Razhnou on 3/3/26.
//

import Foundation
import UIKit

final class FavoritesViewModel {
    let photosStore: PhotosStore
    let likedStore: CoreDataFavoritesStore
    private var likedPhotos: [FavoritePhotoItem] = []
    
    init(photosStore: PhotosStore, likedStore: CoreDataFavoritesStore) {
        self.photosStore = photosStore
        self.likedStore = likedStore
    }
    
    var onError: ((_ message: String, _ retry: (() -> Void)?) -> Void)?
    var onReloadCollection: (() -> Void)?
    
    func reloadAll() {
        self.likedPhotos = self.likedStore.allFavorites()
        onReloadCollection?()
    }
    
    func toggleLike(with id: String) {
        guard let item = self.likedPhotos.first(where: { $0.photo.id == id })?.photo else { return }
        likedStore.toggle(photo: item)
        delete(item)
        onReloadCollection?()
    }
    
    func getAllLiked() -> [FavoritePhotoItem] {
        return self.likedPhotos
    }
    
    func getLikedCount() -> Int {
        return self.likedPhotos.count
    }
    
    func getItem(at index: Int) -> FavoritePhotoItem {
        return self.likedPhotos[index]
    }
    
    func isLiked(at index: Int) -> Bool {
        let item = self.likedPhotos[index].photo.id
        return self.likedStore.isLiked(item)
    }
    
    private func delete(_ photo: Photo) {
        if let index = likedPhotos.firstIndex(where: { $0.photo.id == photo.id }) {
            likedPhotos.remove(at: index)
        }
    }
}
