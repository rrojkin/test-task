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
        return self.viewModel.sharedPhotosStore.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = self.photoCollection.dequeueReusableCell(withReuseIdentifier: String(describing: PhotoCollectionCell.self), for: indexPath) as! PhotoCollectionCell
        if self.viewModel.sharedPhotosStore.count > 0 {
            // urls.small looks much much better
            let photoString = self.viewModel.sharedPhotosStore.photos[indexPath.item].urls.thumb
            let vm = PhotoCollectionViewModel(isLiked: self.viewModel.isLiked(at: indexPath.item), url: photoString, onLikeTapped: {
                self.viewModel.toggleLike(at: indexPath.item)
            })
            
            vm.showAlert = { alert in
                self.present(alert, animated: true)
            }
            
            cell.configure(with: vm)
        }
        return cell
    }
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        1
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let screenWidth = UIScreen.main.bounds.width * 0.5
        let defaultHeight = 250.0
        
        if self.viewModel.sharedPhotosStore.photos.isEmpty {
            return CGSize(width: screenWidth, height: defaultHeight)
        }
        
        let multiplier = CGFloat(self.viewModel.sharedPhotosStore.photos[indexPath.item].height) / CGFloat(self.viewModel.sharedPhotosStore.photos[indexPath.item].width)
        
        return CGSize(width: screenWidth, height: screenWidth * multiplier)
    }
}

