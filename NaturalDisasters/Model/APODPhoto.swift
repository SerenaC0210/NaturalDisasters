//
//  APODPhoto.swift
//  NaturalDisasters
//
//  Created by Serena Chen on 12/4/25.
//

import Foundation

struct APODPhoto: Codable, Identifiable {
    let date: String
    let title: String
    let explanation: String
    let url: String
    let hdurl: String?
    let mediaType: String
    let copyright: String?
    
    var id: String { date }
    
    enum CodingKeys: String, CodingKey {
        case date
        case title
        case explanation
        case url
        case hdurl
        case mediaType = "media_type"
        case copyright
    }
}
