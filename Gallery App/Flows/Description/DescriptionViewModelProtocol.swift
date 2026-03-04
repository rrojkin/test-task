//
//  DescriptionViewModelProtocol.swift
//  Gallery App
//
//  Created by Antony Razhnou on 3/4/26.
//

import Foundation

enum DescriptionUpdate {
    case reloadAll
    case reloadItem(Int)
}

protocol DescriptionViewModelProtocol {
    var currentPhoto: Photo { get }
    var ratio: CGFloat { get }
    var isLiked: Bool { get }
    
    var onUpdate: ((DescriptionUpdate) -> Void)? { get set }
    
    func goNext() -> Bool
    func goPrev() -> Bool
    func toggleLike()
}
