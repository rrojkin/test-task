//
//  MansoryLayout.swift
//  Gallery App
//
//  Created by Antony Razhnou on 2/22/26.
//

import Foundation
import UIKit

protocol MasonryLayoutDelegate: AnyObject {
    func collectionView(_ collectionView: UICollectionView,
                        heightForItemAt indexPath: IndexPath,
                        columnWidth: CGFloat) -> CGFloat
}

final class MasonryLayout: UICollectionViewLayout {
    
    weak var delegate: MasonryLayoutDelegate?
    
    private let numberOfColumns = 2
    private var cache: [UICollectionViewLayoutAttributes] = []
    private var contentHeight: CGFloat = 0
    
    private var columnWidth: CGFloat {
        guard let collectionView = collectionView else { return 0 }
        return collectionView.bounds.width / CGFloat(numberOfColumns)
    }
    
    override var collectionViewContentSize: CGSize {
        CGSize(width: collectionView?.bounds.width ?? 0,
               height: contentHeight)
    }
    
    override func prepare() {
        guard let collectionView = collectionView else { return }
        guard cache.isEmpty else { return }
        
        contentHeight = 0
        cache.removeAll()
        
        var columnHeights = Array(repeating: CGFloat(0), count: numberOfColumns)
        var xOffsets: [CGFloat] = []
        
        for column in 0..<numberOfColumns {
            xOffsets.append(CGFloat(column) * columnWidth)
        }
        
        for item in 0..<collectionView.numberOfItems(inSection: 0) {
            
            let indexPath = IndexPath(item: item, section: 0)
            
            guard let itemHeight = delegate?
                .collectionView(collectionView,
                                heightForItemAt: indexPath,
                                columnWidth: columnWidth)
            else { continue }
            
            let column = columnHeights.firstIndex(of: columnHeights.min()!)!
            
            let frame = CGRect(x: xOffsets[column],
                               y: columnHeights[column],
                               width: columnWidth,
                               height: itemHeight)
            
            let attributes = UICollectionViewLayoutAttributes(forCellWith: indexPath)
            attributes.frame = frame
            cache.append(attributes)
            
            columnHeights[column] += itemHeight
        }
        
        contentHeight = columnHeights.max() ?? 0
    }
    
    override func layoutAttributesForElements(in rect: CGRect)
    -> [UICollectionViewLayoutAttributes]? {
        
        cache.filter { $0.frame.intersects(rect) }
    }
    
    override func layoutAttributesForItem(at indexPath: IndexPath)
    -> UICollectionViewLayoutAttributes? {
        
        cache.first { $0.indexPath == indexPath }
    }
    
    override func shouldInvalidateLayout(forBoundsChange newBounds: CGRect) -> Bool {
        return newBounds.width != collectionView?.bounds.width
    }
    
    override func invalidateLayout() {
        super.invalidateLayout()
        cache.removeAll()
        contentHeight = 0
    }
}
