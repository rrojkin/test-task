//
//  MainView+CollectionViewDataSource.swift
//  Gallery App
//
//  Created by Antony Razhnou on 2/24/26.
//

import Foundation
import UIKit

extension MainView: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.viewModel.photoCollection.count == 0 ? 20 : self.viewModel.photoCollection.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = self.photoCollection.dequeueReusableCell(withReuseIdentifier: String(describing: PhotoCollectionCell.self), for: indexPath) as! PhotoCollectionCell
        if self.viewModel.photoCollection.count > 0 {
            // urls.small looks much much better
            let photoString = self.viewModel.photoCollection[indexPath.item].urls.thumb
            cell.configure(with:PhotoCollectionViewModel(isLiked: self.viewModel.isLiked(at: indexPath.item), url: photoString, onLikeTapped: {
                self.viewModel.toggleLike(at: indexPath.item)
            }))
        }
        return cell
    }
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        1
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let screenWidth = UIScreen.main.bounds.width * 0.5
        
        if self.viewModel.photoCollection.isEmpty {
            return CGSize(width: UIScreen.main.bounds.width * 0.5, height: 250)
        }
        
        let multiplier = CGFloat(self.viewModel.photoCollection[indexPath.item].height) / CGFloat(self.viewModel.photoCollection[indexPath.item].width)
        
        return CGSize(width: screenWidth, height: screenWidth * multiplier)
    }
}

