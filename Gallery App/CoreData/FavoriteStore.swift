//
//  FavoriteStore.swift
//  Gallery App
//
//  Created by Antony Razhnou on 3/3/26.
//

import Foundation

protocol FavoritesStore {
    func isLiked(_ id: String) -> Bool
    func toggle(photo: Photo)
    func allFavorites() -> [FavoritePhotoItem]
}
