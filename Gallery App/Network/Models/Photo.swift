//
//  Photo.swift
//  Gallery App
//
//  Created by Antony Razhnou on 2/19/26.
//

import Foundation

struct Photo: Codable {
    let id: String
    let width: Int
    let height: Int
    let urls: Urls
    let description: String?
}
