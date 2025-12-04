//
//  NASAService.swift
//  NaturalDisasters
//
//  Created by Serena Chen on 12/4/25.
//

import Foundation

class NASAService {
    private let apiKey = APIKeys.nasaAPIKey
    
    // Fetch EONET
    func fetchDisasters() async throws -> [DisasterEvent] {
        let url = URL(string: "https://eonet.gsfc.nasa.gov/api/v2.1/events")!
        
        let (data, _) = try await URLSession.shared.data(from: url)
        
        let response = try JSONDecoder().decode(DisasterResponse.self, from: data)
        
        return response.events
    }
    
    // Fetch APOD
    func fetchAPOD() async throws -> APODPhoto {
        let url = URL(string: "https://api.nasa.gov/planetary/apod?api_key=\(apiKey)")!
        
        let (data, _) = try await URLSession.shared.data(from: url)
        
        let photo = try JSONDecoder().decode(APODPhoto.self, from: data)
        
        return photo
    }
}
