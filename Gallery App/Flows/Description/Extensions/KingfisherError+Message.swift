//
//  KingfisherError+Message.swift
//  Gallery App
//
//  Created by Antony Razhnou on 3/5/26.
//

import Foundation
import Kingfisher

extension KingfisherError {
    var userMessage: String {
        if case .requestError(let reason) = self {
            switch reason {
            case .taskCancelled:
                return Strings.Error.requestCancelled
            default:
                return Strings.Error.networkIssue
            }
        }
        if case .responseError = self { return Strings.Error.invalidResponse }
        if case .cacheError = self { return Strings.Error.cacheError }
        return Strings.Error.imageLoadGeneric
    }
}
