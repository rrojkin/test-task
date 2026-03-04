//
//  FavoritesView+CollectionViewDelegate.swift
//  Gallery App
//
//  Created by Antony Razhnou on 3/3/26.
//

import Foundation
import UIKit

extension FavoritesView: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let detailVM = LikedDescriptionViewModel(photosStore: self.viewModel.photosStore, likedStore: self.viewModel.likedStore, photo: self.viewModel.getItem(at: indexPath.item))
        
        detailVM.updateCollectionCell = { [weak self] index in
            guard let self else { return }
            self.viewModel.reloadAll()
        }
        
        let detailVC = DescriptionView(viewModel: detailVM)
        detailVC.modalPresentationStyle = .overCurrentContext
        present(detailVC, animated: false)
    }
}
