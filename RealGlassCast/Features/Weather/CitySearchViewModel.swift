//
//  CitySearchViewModel.swift
//  RealGlassCast
//
//  Created by Dheeraj on 18/01/26.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class CitySearchViewModel: ObservableObject {
    @Published var searchText: String = ""
    @Published var searchResults: [CitySearchResult] = []
    @Published var isSearching: Bool = false
    @Published var error: WeatherError?
    
    private let geocodingService = GeocodingService.shared
    private var searchTask: Task<Void, Never>?
    
    func searchCities() {
        // Cancel previous search
        searchTask?.cancel()
        
        guard !searchText.trimmingCharacters(in: .whitespaces).isEmpty else {
            searchResults = []
            return
        }
        
        isSearching = true
        error = nil
        
        let query = searchText.trimmingCharacters(in: .whitespaces)
        searchTask = Task {
            do {
                let responses = try await geocodingService.searchCities(query: query, limit: 5)
                
                // Check if task was cancelled
                guard !Task.isCancelled else { return }
                
                searchResults = responses.map { response in
                    CitySearchResult(
                        name: response.name,
                        state: response.state,
                        country: response.country,
                        latitude: response.lat,
                        longitude: response.lon
                    )
                }
                isSearching = false
            } catch let weatherError as WeatherError {
                guard !Task.isCancelled else { return }
                self.error = weatherError
                searchResults = []
                isSearching = false
            } catch _ {
                guard !Task.isCancelled else { return }
                self.error = WeatherError.unknownError
                searchResults = []
                isSearching = false
            }
        }
    }
    
    func clearSearch() {
        searchTask?.cancel()
        searchText = ""
        searchResults = []
        error = nil
    }
}
