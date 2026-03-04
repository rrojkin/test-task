//
//  ViewModel.swift
//  Gallery App
//
//  Created by Antony Razhnou on 2/23/26.
//

import Foundation

import Foundation

final class MainViewModel {
    private let photosStore: PhotosStore
    private let likedStore: CoreDataFavoritesStore
    
    var onInitialReload: (() -> Void)?
    var onInsertItems: ((_ indexPaths: [IndexPath]) -> Void)?
    var onError: ((_ message: String, _ retry: (() -> Void)?) -> Void)?
    
    init(photosStore: PhotosStore, likedStore: CoreDataFavoritesStore) {
        self.photosStore = photosStore
        self.likedStore = likedStore
        
        photosStore.onReset = { [weak self] in self?.onInitialReload?() }
        photosStore.onAppend = { [weak self] indexPaths in self?.onInsertItems?(indexPaths) }
        photosStore.onError = { [weak self] msg, retry in self?.onError?(msg, retry) }
    }
    
    var count: Int { photosStore.count }
    func photo(at index: Int) -> Photo { photosStore.photo(at: index) }
    
    func loadInitial() { photosStore.loadInitial() }
    func tryLoadNextIfNeeded(currentIndex: Int) { photosStore.tryLoadNextIfNeeded(currentIndex: currentIndex) }
    
    func isLiked(at index: Int) -> Bool {
        likedStore.isLiked(photo(at: index).id)
    }
    
    func toggleLike(at index: Int) {
        likedStore.toggle(photo: photo(at: index))
    }
    
    var sharedPhotosStore: PhotosStore { photosStore }
    var sharedLikedStore: CoreDataFavoritesStore { likedStore }
}
