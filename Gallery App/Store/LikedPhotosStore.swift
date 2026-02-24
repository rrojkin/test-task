//
//  LikedPhotosStore.swift
//  Gallery App
//
//  Created by Antony Razhnou on 2/24/26.
//

import Foundation

class LikedPhotosStore {
    
    private let key = "likedPhotoIDs"
    private var likedIDs: Set<String> = []
    
    init() {
        load()
    }
        
    func isLiked(_ id: String) -> Bool {
        likedIDs.contains(id)
    }
    
    func like(_ id: String) {
        likedIDs.insert(id)
        save()
    }
    
    func unlike(_ id: String) {
        likedIDs.remove(id)
        save()
    }
    
    func toggle(_ id: String) {
        if likedIDs.contains(id) {
            likedIDs.remove(id)
        } else {
            likedIDs.insert(id)
        }
        save()
    }
    
    func allLikedIDs() -> Set<String> {
        likedIDs
    }
        
    private func load() {
        let array = UserDefaults.standard.array(forKey: key) as? [String] ?? []
        likedIDs = Set(array)
    }
    
    private func save() {
        UserDefaults.standard.set(Array(likedIDs), forKey: key)
    }
}
