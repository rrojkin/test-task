//
//  CoreDataFavoritesStore.swift
//  Gallery App
//
//  Created by Antony Razhnou on 3/3/26.
//

import Foundation
import CoreData

final class CoreDataFavoritesStore: FavoritesStore {
    
    private let context: NSManagedObjectContext
    
    init(context: NSManagedObjectContext = CoreDataStack.shared.viewContext) {
        self.context = context
    }
    
    func isLiked(_ id: String) -> Bool {
        let request = FavoritePhoto.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id)
        request.fetchLimit = 1
        
        do {
            return (try context.count(for: request)) > 0
        } catch {
            assertionFailure("CoreData isLiked error: \(error)")
            return false
        }
    }
    
    func toggle(photo: Photo) {
        if let existing = fetchEntity(id: photo.id) {
            context.delete(existing)
            save()
            return
        }
        
        let entity = FavoritePhoto(context: context)
        entity.id = photo.id
        entity.width = Int32(photo.width)
        entity.height = Int32(photo.height)
        entity.thumbUrl = photo.urls.thumb
        entity.regularUrl = photo.urls.regular
        entity.createdAt = Date()
        
        save()
    }
    
    func allFavorites() -> [FavoritePhotoItem] {
        let request = FavoritePhoto.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        
        do {
            let result = try context.fetch(request)
            
            return result.compactMap { e in
                guard
                    let id = e.id,
                    let thumb = e.thumbUrl,
                    let regular = e.regularUrl,
                    let createdAt = e.createdAt
                else { return nil }
                
                let photo = Photo(
                    id: id,
                    width: Int(e.width),
                    height: Int(e.height),
                    urls: Urls(
                        regular: regular,
                        small: regular,   // or thumb, depending on your API
                        thumb: thumb
                    ),
                    description: nil
                )
                
                return FavoritePhotoItem(
                    photo: photo,
                    createdAt: createdAt
                )
            }
            
        } catch {
            assertionFailure("CoreData allFavorites error: \(error)")
            return []
        }
    }
    
    // MARK: - Private
    
    private func fetchEntity(id: String) -> FavoritePhoto? {
        let request = FavoritePhoto.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id)
        request.fetchLimit = 1
        
        do {
            return try context.fetch(request).first
        } catch {
            assertionFailure("CoreData fetchEntity error: \(error)")
            return nil
        }
    }
    
    private func save() {
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            assertionFailure("CoreData save error: \(error)")
        }
    }
}
