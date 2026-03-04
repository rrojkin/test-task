//
//  PhotosStore.swift
//  Gallery App
//
//  Created by Antony Razhnou on 3/3/26.
//

import Foundation

final class PhotosStore {
    private(set) var photos: [Photo] = []
    private(set) var state = StateModel()
    
    private let networkManager: NetworkManager
    
    var onReset: (() -> Void)?
    var onAppend: ((_ indexPaths: [IndexPath]) -> Void)?
    var onError: ((_ message: String, _ retry: (() -> Void)?) -> Void)?
    
    init(networkManager: NetworkManager = NetworkManager()) {
        self.networkManager = networkManager
    }
    
    var count: Int { photos.count }
    
    func photo(at index: Int) -> Photo { photos[index] }
    
    func loadInitial() {
        networkManager.loadNext { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                switch result {
                case .success(let newPhotos):
                    self.photos = newPhotos
                    self.onReset?()
                    
                case .failure(let error):
                    self.onError?(error.localizedDescription, { [weak self] in self?.loadInitial() })
                }
            }
        }
    }
    
    func tryLoadNextIfNeeded(currentIndex: Int) {
        guard state.hasMore else { return }
        
        let threshold = 8
        let triggerIndex = max(0, photos.count - threshold)
        guard currentIndex >= triggerIndex else { return }
        
        guard photos.count != state.lastTriggeredItemCount else { return }
        guard !state.isLoadingNext else { return }
        
        state.isLoadingNext = true
        state.lastTriggeredItemCount = photos.count
        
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
                    
                    let start = self.photos.count
                    self.photos.append(contentsOf: newPhotos)
                    let end = self.photos.count
                    
                    let indexPaths = (start..<end).map { IndexPath(item: $0, section: 0) }
                    self.onAppend?(indexPaths)
                    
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
    
    func findItemWith(id: String) -> Photo? {
        return photos.first(where: { $0.id == id })
    }
}
