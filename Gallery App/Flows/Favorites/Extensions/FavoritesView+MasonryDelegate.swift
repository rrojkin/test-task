//
//  FavoritesView+MasonryDelegate.swift
//  Gallery App
//
//  Created by Antony Razhnou on 3/3/26.
//

import Foundation
import UIKit

extension FavoritesView: MasonryLayoutDelegate {
    func collectionView(_ collectionView: UICollectionView,
                        heightForItemAt indexPath: IndexPath,
                        columnWidth: CGFloat) -> CGFloat {
        
        guard !viewModel.getAllLiked().isEmpty else { return 250 }
        
        let photo = viewModel.getItem(at: indexPath.item).photo
        let ratio = CGFloat(photo.height) / CGFloat(photo.width)
        return columnWidth * ratio
    }
}
