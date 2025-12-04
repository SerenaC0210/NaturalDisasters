//
//  NASAService.swift
//  NaturalDisasters
//
//  Created by Serena Chen on 12/4/25.
//

import Foundation

class NASAService {
    private let apiKey = APIKey.nasaAPIKey
    
    // Fetch EONET - doesn't need an API key
    func fetchDisasters() async throws -> [DisasterEvent] {
        // originally took too long so I limited how much data we fetch from the API
        let url = URL(string: "https://eonet.gsfc.nasa.gov/api/v2.1/events?status=all&limit=200")!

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
