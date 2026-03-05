//
//  Strings.swift
//  Gallery App
//
//  Created by Antony Razhnou on 3/5/26.
//

import Foundation

enum Strings {
    
    enum Tab {
        static let all = NSLocalizedString("tab.all", comment: "")
        static let favorites = NSLocalizedString("tab.favorites", comment: "")
    }
    
    enum Common {
        static let ok = NSLocalizedString("common.ok", comment: "")
        static let retry = NSLocalizedString("common.retry", comment: "")
    }
    
    enum Alert {
        static let oopsTitle = NSLocalizedString("alert.oops.title", comment: "")
        static let imageLoadFailedTitle = NSLocalizedString("alert.imageLoadFailed.title", comment: "")
    }
    
    enum Error {
        static let requestCancelled = NSLocalizedString("error.requestCancelled", comment: "")
        static let networkIssue = NSLocalizedString("error.networkIssue", comment: "")
        static let invalidResponse = NSLocalizedString("error.invalidResponse", comment: "")
        static let cacheError = NSLocalizedString("error.cacheError", comment: "")
        static let imageLoadGeneric = NSLocalizedString("error.imageLoadGeneric", comment: "")
    }
    
    enum Label {
        static let noLikedLabel = NSLocalizedString("screen.noLiked", comment: "")
    }
}
