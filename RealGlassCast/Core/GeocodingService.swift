//
//  GeocodingService.swift
//  RealGlassCast
//
//  Created by Dheeraj on 18/01/26.
//

import Foundation

actor GeocodingService {
    static let shared = GeocodingService()
    
    private let baseURL = "https://api.openweathermap.org/geo/1.0"
    private let session = URLSession.shared
    
    private init() {}
    
    // MARK: - Search Cities
    func searchCities(query: String, limit: Int = 5) async throws -> [GeocodingResponse] {
        guard !query.isEmpty else {
            return []
        }
        
        // Access API key from Secrets (accessed within actor context)
        let apiKey = Secrets.openweathermapApiKey
        let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        let urlString = "\(baseURL)/direct?q=\(encodedQuery)&limit=\(limit)&appid=\(apiKey)"
        
        guard let url = URL(string: urlString) else {
            throw WeatherError.invalidURL
        }
        
        do {
            let (data, response) = try await session.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw WeatherError.invalidResponse
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
                throw WeatherError.apiError(httpResponse.statusCode, errorMessage)
            }
            
            let decoder = JSONDecoder()
            let geocodingResponses = try decoder.decode([GeocodingResponse].self, from: data)
            return geocodingResponses
            
        } catch let error as WeatherError {
            throw error
        } catch let error as DecodingError {
            throw WeatherError.decodingError(error)
        } catch {
            throw WeatherError.networkError(error)
        }
    }
}
