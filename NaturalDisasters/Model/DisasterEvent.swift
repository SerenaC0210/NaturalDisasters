//
//  DisasterEvent.swift
//  NaturalDisasters
//
//  Created by Serena Chen on 12/4/25.
//

import Foundation
import SwiftUI

struct DisasterEvent: Codable, Identifiable, Equatable {
    let id: String
    let title: String
    let description: String?
    let link: String?
    let categories: [Category]
    let sources: [Source]
    let geometries: [Geometry]  
    let closed: String?
    
    struct Category: Codable, Equatable {
        let id: Int
        let title: String
    }
    
    struct Source: Codable, Equatable {
        let id: String
        let url: String
    }
    
    struct Geometry: Codable, Equatable {
        let date: String
        let type: String
        let coordinates: [Double]
    }
    
    var categoryName: String{
        categories.first?.title ?? "Unknown"
    }
    
    var isOpen: Bool{
        closed == nil
    }
    
    var closureStatus: String{
        closed == nil ? "Open" : "Closed"
    }
    
    // adding icons depending on type of disaster 
    var categoryIcon: String {
        let categoryLower = categoryName.lowercased()
        
        switch categoryLower {
        case let cat where cat.contains("wildfire") || cat.contains("fire"):
            return "flame.fill"
        case let cat where cat.contains("storm") || cat.contains("hurricane") || cat.contains("cyclone"):
            return "hurricane"
        case let cat where cat.contains("flood"):
            return "water.waves"
        case let cat where cat.contains("volcano"):
            return "mountain.2.fill"
        case let cat where cat.contains("earthquake") || cat.contains("seismic"):
            return "waveform.path.ecg"
        case let cat where cat.contains("ice") || cat.contains("snow"):
            return "snowflake"
        case let cat where cat.contains("drought"):
            return "sun.max.fill"
        case let cat where cat.contains("dust") || cat.contains("haze"):
            return "cloud.fill"
        case let cat where cat.contains("landslide"):
            return "mountain.2.fill"
        case let cat where cat.contains("temperature"):
            return "thermometer.medium"
        case let cat where cat.contains("sea") || cat.contains("lake"):
            return "drop.fill"
        default:
            return "exclamationmark.triangle.fill"
        }
    }
    
    var categoryColor: Color {
        let categoryLower = categoryName.lowercased()
        
        switch categoryLower {
        case let cat where cat.contains("wildfire") || cat.contains("fire"):
            return .orange
        case let cat where cat.contains("storm") || cat.contains("hurricane"):
            return .blue
        case let cat where cat.contains("flood"):
            return .cyan
        case let cat where cat.contains("volcano"):
            return .red
        case let cat where cat.contains("earthquake"):
            return .brown
        case let cat where cat.contains("ice") || cat.contains("snow"):
            return .mint
        case let cat where cat.contains("drought"):
            return .yellow
        default:
            return .gray
        }
    }
}

struct DisasterResponse: Codable, Equatable {
    let title: String
    let description: String
    let link: String
    let events: [DisasterEvent]
}
