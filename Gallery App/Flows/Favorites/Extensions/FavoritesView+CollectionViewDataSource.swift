//
//  FavoritesView+CollectionViewDataSource.swift
//  Gallery App
//
//  Created by Antony Razhnou on 3/3/26.
//

import Foundation
import UIKit

extension FavoritesView: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.viewModel.getLikedCount()
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = self.photoCollection.dequeueReusableCell(withReuseIdentifier: String(describing: PhotoCollectionCell.self), for: indexPath) as! PhotoCollectionCell
        
        let item =  self.viewModel.getItem(at: indexPath.item)
        
        let isLiked = self.viewModel.isLiked(at: indexPath.item)
        let url = item.photo.urls.thumb
        
        let viewModel = PhotoCollectionViewModel(isLiked: isLiked, url: url) {
            self.viewModel.toggleLike(with: item.photo.id)
        }
        
        viewModel.showAlert = { alert in
            self.present(alert, animated: true)
        }
        
        cell.configure(with: viewModel)
        return cell
    }
}
