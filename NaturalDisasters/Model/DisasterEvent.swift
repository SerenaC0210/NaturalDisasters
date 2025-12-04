//
//  DisasterEvent.swift
//  NaturalDisasters
//
//  Created by Serena Chen on 12/4/25.
//

import Foundation

struct DisasterEvent: Codable, Identifiable {
    let id: String
    let title: String
    let description: String?
    let link: String?
    let categories: [Category]
    let sources: [Source]
    let geometry: [Geometry]  
    let closed: String?
    
    struct Category: Codable {
        let id: String
        let title: String
    }
    
    struct Source: Codable {
        let id: String
        let url: String
    }
    
    struct Geometry: Codable {
        let date: String
        let type: String
        let coordinates: [Double]
    }
    
    var categoryName: String {
        categories.first?.title ?? "Unknown"
    }
    
    var isOpen: Bool {
        closed == nil
    }
    
    var closureStatus: String {
        closed == nil ? "Open" : "Closed"
    }
}

struct DisasterResponse: Codable {
    let title: String
    let description: String
    let link: String
    let events: [DisasterEvent]
}
