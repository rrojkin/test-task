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
        guard !viewModel.photoCollection.isEmpty else { return }
        
        viewModel.tryLoadNextIfNeeded(currentIndex: indexPath.item)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let detailVM = DescriptionViewModel(mainVM: self.viewModel, index: indexPath.item)
        detailVM.updateCollectionCell = {
            self.photoCollection.reloadItems(at: [IndexPath.init(item: detailVM.index, section: 0)])
        }
        
        let detailVC = DescriptionView(viewModel: detailVM)
        detailVC.modalPresentationStyle = .overCurrentContext
        present(detailVC, animated: false)
    }
}
