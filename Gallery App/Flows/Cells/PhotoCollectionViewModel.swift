//
//  PhotoCollectionViewModel.swift
//  Gallery App
//
//  Created by Antony Razhnou on 2/24/26.
//

import Foundation
import UIKit

class PhotoCollectionViewModel {
    var isLiked: Bool = false
    var url: String = ""
    var onLikeTapped: (() -> Void)?
    
    init(isLiked: Bool, url: String, onLikeTapped: (() -> Void)? = nil) {
        self.isLiked = isLiked
        self.url = url
        self.onLikeTapped = onLikeTapped
    }
}
