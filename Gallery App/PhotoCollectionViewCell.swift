//
//  PhotoCollectionViewCell.swift
//  Gallery App
//
//  Created by Antony Razhnou on 2/19/26.
//

import UIKit

class PhotoCollectionViewCell: UICollectionViewCell {
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.backgroundColor = .red
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        print("loaded")
    }
}
