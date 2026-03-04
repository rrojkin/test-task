//
//  DescriptionViewModelProtocol.swift
//  Gallery App
//
//  Created by Antony Razhnou on 3/4/26.
//

import Foundation

protocol DescriptionViewModelProtocol {
    var currentPhoto: Photo { get }
    var ratio: CGFloat { get }
    var isLiked: Bool { get }
    var updateCollectionCell: ((_ index: Int) -> Void)? { get }
    
    func goNext() -> Bool
    func goPrev() -> Bool
    func toggleLike()
}
