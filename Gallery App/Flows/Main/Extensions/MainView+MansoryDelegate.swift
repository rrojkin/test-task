//
//  MainView+MansoryDelegate.swift
//  Gallery App
//
//  Created by Antony Razhnou on 2/23/26.
//

import Foundation
import UIKit

extension MainView: MasonryLayoutDelegate {
    
    func collectionView(_ collectionView: UICollectionView,
                        heightForItemAt indexPath: IndexPath,
                        columnWidth: CGFloat) -> CGFloat {
        
        guard viewModel.sharedPhotosStore.count > 0 else { return 250 }
        
        let photo = viewModel.sharedPhotosStore.photos[indexPath.item]
        let ratio = CGFloat(photo.height) / CGFloat(photo.width)
        return columnWidth * ratio
    }
}
