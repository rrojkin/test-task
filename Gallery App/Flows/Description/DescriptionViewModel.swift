//
//  DescriptionViewModel.swift
//  Gallery App
//
//  Created by Antony Razhnou on 2/24/26.
//

import Foundation
import UIKit
import Kingfisher

class DescriptionViewModel {
    private let mainVM: MainViewModel
    private(set) var index: Int
    
    init(mainVM: MainViewModel, index: Int) {
        self.mainVM = mainVM
        self.index = index
    }
    
    var currentPhoto: Photo {
        mainVM.photoCollection[index]
    }
    
    var ratio: CGFloat {
        CGFloat(currentPhoto.height) / CGFloat(currentPhoto.width)
    }
    
    var isLiked: Bool {
        mainVM.isLiked(at: index)
    }
    
    var updateCollectionCell: (() -> Void)?

    
    private func canGoNext() -> Bool { index + 1 < mainVM.photoCollection.count }
    private func canGoPrev() -> Bool { index - 1 >= 0 }
    
    func goNext() -> Bool {
        guard canGoNext() else { return false }
        index += 1
        mainVM.tryLoadNextIfNeeded(currentIndex: index)
        prefetchNext()
        return true
    }
    
    func goPrev() -> Bool {
        guard canGoPrev() else { return false }
        index -= 1
        prefetchNext()
        return true
    }
    
    func prefetchNext() {
        guard canGoNext(), let url = URL(string: mainVM.photoCollection[index + 1].urls.regular) else { return }
        ImagePrefetcher(urls: [url]).start()
    }
    
    func toggleLike() {
        mainVM.toggleLike(at: index)
    }
}
