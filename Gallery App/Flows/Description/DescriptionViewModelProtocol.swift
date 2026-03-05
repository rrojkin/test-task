//
//  DescriptionViewModelProtocol.swift
//  Gallery App
//
//  Created by Antony Razhnou on 3/4/26.
//

import Foundation
import Kingfisher

enum DescriptionUpdate {
    case reloadAll
    case reloadItem(Int)
}

protocol DescriptionViewModelProtocol: AnyObject {
    var onUpdate: ((DescriptionUpdate) -> Void)? { get set }
    var onStateChanged: ((DescriptionViewState) -> Void)? { get set }
    var onError: ((String, (() -> Void)?) -> Void)? { get set }
    var onClose: (() -> Void)? { get set }
    
    func onAppear()
    func didTapLike()
    func didSwipeLeft()
    func didSwipeRight()
    
    func imageDidLoad()
    func imageFailed(_ error: KingfisherError)
}
