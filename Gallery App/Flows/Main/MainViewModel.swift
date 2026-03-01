//
//  ViewModel.swift
//  Gallery App
//
//  Created by Antony Razhnou on 2/23/26.
//

import Foundation

final class MainViewModel {
    var photoCollection: [Photo] = []
    var likedPhotos: Set<String> = []
    var state = StateModel()
    private let networkManager = NetworkManager()
    private let likedStore = LikedPhotosStore()
    
    var onInitialReload: (() -> Void)?
    var onInsertItems: ((_ indexPaths: [IndexPath]) -> Void)?
    var onError: ((_ message: String, _ retry: (() -> Void)?) -> Void)?
    
    func loadInitial() {
        networkManager.loadNext { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                switch result {
                case .success(let newPhotos):
                    self.photoCollection = newPhotos
                    self.onInitialReload?()
                case .failure(let error):
                    self.onError?(error.localizedDescription, { [weak self] in self?.loadInitial() })
                }
            }
        }
    }
    
    func tryLoadNextIfNeeded(currentIndex: Int) {
        guard state.hasMore else { return }
        
        let threshold = 8
        let triggerIndex = max(0, photoCollection.count - threshold)
        guard currentIndex >= triggerIndex else { return }
        
        guard photoCollection.count != state.lastTriggeredItemCount else { return }
        guard !state.isLoadingNext else { return }
        
        state.isLoadingNext = true
        state.lastTriggeredItemCount = photoCollection.count
        
        networkManager.loadNext { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                self.state.isLoadingNext = false
                
                switch result {
                case .success(let newPhotos):
                    if newPhotos.isEmpty {
                        self.state.hasMore = false
                        return
                    }
                    
                    let start = self.photoCollection.count
                    self.photoCollection.append(contentsOf: newPhotos)
                    let end = self.photoCollection.count
                    
                    let indexPaths = (start..<end).map { IndexPath(item: $0, section: 0) }
                    self.onInsertItems?(indexPaths)
                    
                case .failure(let error):
                    self.onError?(error.localizedDescription, { [weak self] in
                        guard let self else { return }
                        self.state.lastTriggeredItemCount = -1
                        self.tryLoadNextIfNeeded(currentIndex: currentIndex)
                    })
                }
            }
        }
    }
    
    func isLiked(at index: Int) -> Bool {
        let id = photoCollection[index].id
        return self.likedStore.isLiked(id)
    }
    
    func toggleLike(at index: Int) {
        let id = photoCollection[index].id
        likedStore.toggle(id)
    }
}
