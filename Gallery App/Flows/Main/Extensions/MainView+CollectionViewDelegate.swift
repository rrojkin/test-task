//
//  MainView+CollectionViewDelegate.swift
//  Gallery App
//
//  Created by Antony Razhnou on 2/24/26.
//

import Foundation
import UIKit

extension MainView: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView,
                        willDisplay cell: UICollectionViewCell,
                        forItemAt indexPath: IndexPath) {
        guard viewModel.count > 0 else { return }
        
        viewModel.tryLoadNextIfNeeded(currentIndex: indexPath.item)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let detailVM = DescriptionViewModel(
            photosStore: viewModel.sharedPhotosStore,
            likedStore: viewModel.sharedLikedStore,
            index: indexPath.item
        )
        
        detailVM.updateCollectionCell = { [weak self] index in
            guard let self else { return }
            self.photoCollection.reloadItems(at: [IndexPath(item: index, section: 0)])
        }
        
        let detailVC = DescriptionView(viewModel: detailVM)
        detailVC.modalPresentationStyle = .overCurrentContext
        present(detailVC, animated: false)
    }
}
