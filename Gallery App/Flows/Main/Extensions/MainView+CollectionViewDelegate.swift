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
        
        detailVM.onUpdate = { [weak self] update in
            guard let self else { return }
            
            switch update {
            case .reloadItem(let index):
                self.photoCollection.reloadItems(at: [IndexPath(item: index, section: 0)])
                
            case .reloadAll:
                self.photoCollection.reloadData()
                self.photoCollection.collectionViewLayout.invalidateLayout()
            }
        }
        
        let detailVC = DescriptionView(viewModel: detailVM)
        detailVC.modalPresentationStyle = .overCurrentContext
        present(detailVC, animated: false)
    }
}
