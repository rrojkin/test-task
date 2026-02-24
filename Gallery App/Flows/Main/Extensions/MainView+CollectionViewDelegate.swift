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
}
