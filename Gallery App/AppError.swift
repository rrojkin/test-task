//
//  AppError.swift
//  Gallery App
//
//  Created by Antony Razhnou on 3/1/26.
//

import Foundation

enum AppError: LocalizedError {
    case invalidURL
    case transport(Error)                // например, нет интернета
    case noResponse
    case httpStatus(code: Int)
    case emptyData
    case decoding(Error)
    case rateLimited                      // 429
    case unauthorized                      // 401
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Something went wrong with the request URL."
        case .transport(let error):
            // Часто тут приходит URLError (no internet, timeout, etc.)
            return AppError.humanReadableTransport(error)
        case .noResponse:
            return "No response from the server."
        case .httpStatus(let code):
            return "Server error (code \(code)). Please try again."
        case .emptyData:
            return "Server returned empty data."
        case .decoding:
            return "We couldn’t read the data from the server."
        case .rateLimited:
            return "Too many requests. Please wait a bit and try again."
        case .unauthorized:
            return "Authorization failed. Check your API key."
        case .unknown:
            return "Unexpected error. Please try again."
        }
    }
    
    private static func humanReadableTransport(_ error: Error) -> String {
        if let urlError = error as? URLError {
            switch urlError.code {
            case .notConnectedToInternet:
                return "No internet connection."
            case .timedOut:
                return "Request timed out. Please try again."
            case .cannotFindHost, .cannotConnectToHost, .dnsLookupFailed:
                return "Cannot connect to the server."
            case .networkConnectionLost:
                return "Connection was lost. Please retry."
            default:
                return "Network error. Please try again."
            }
        }
        return "Network error. Please try again."
    }
}
