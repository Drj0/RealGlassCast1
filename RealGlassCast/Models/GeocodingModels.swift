//
//  GeocodingModels.swift
//  RealGlassCast
//
//  Created by Dheeraj on 18/01/26.
//

import Foundation

// MARK: - Geocoding Response
struct GeocodingResponse: Codable, @unchecked Sendable {
    let name: String
    let localNames: [String: String]?
    let lat: Double
    let lon: Double
    let country: String
    let state: String?
    
    enum CodingKeys: String, CodingKey {
        case name
        case localNames = "local_names"
        case lat
        case lon
        case country
        case state
    }
}

// MARK: - Search Result
struct CitySearchResult: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let state: String?
    let country: String
    let latitude: Double
    let longitude: Double
    
    var displayName: String {
        if let state = state {
            return "\(name), \(state), \(country)"
        }
        return "\(name), \(country)"
    }
}
