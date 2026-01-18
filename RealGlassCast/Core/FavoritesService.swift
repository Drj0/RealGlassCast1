//
//  FavoritesService.swift
//  RealGlassCast
//
//  Created by Dheeraj on 18/01/26.
//

import Foundation
import SwiftData
import Combine

/// Service for managing favorite cities using SwiftData and Supabase
@MainActor
final class FavoritesService: ObservableObject {
    
    /// Shared singleton instance
    static let shared = FavoritesService()
    
    @Published private(set) var favorites: [FavoriteCity] = []
    
    private var modelContext: ModelContext?
    private var currentUserEmail: String?
    private let repository = FavoritesRepository()
    
    private init() {}
    
    /// Configures the service with a model context
    func configure(with context: ModelContext) {
        self.modelContext = context
        fetchFavorites()
    }
    
    /// Sets the current user for filtering favorites and triggers sync
    func setCurrentUser(email: String?) {
        self.currentUserEmail = email
        fetchFavorites()
        
        // Sync with Supabase if user is logged in
        if email != nil {
            Task {
                await syncFavorites()
            }
        }
    }
    
    /// Fetches all favorites for the current user
    func fetchFavorites() {
        guard let context = modelContext else { return }
        
        let descriptor = FetchDescriptor<FavoriteCity>(
            sortBy: [SortDescriptor(\.addedAt, order: .reverse)]
        )
        
        do {
            let allFavorites = try context.fetch(descriptor)
            // Filter by current user (nil matches guest users)
            favorites = allFavorites.filter { $0.userEmail == currentUserEmail }
        } catch {
            print("❌ Failed to fetch favorites: \(error)")
            favorites = []
        }
    }
    
    /// Syncs favorites with Supabase
    func syncFavorites() async {
        guard let context = modelContext, let email = currentUserEmail else { return }
        
        do {
            let remoteFavorites = try await repository.fetchFavorites()
            var hasChanges = false
            
            for remote in remoteFavorites {
                let country = remote.country ?? "Unknown"
                if !isFavorite(name: remote.city_name, country: country) {
                    let newFavorite = remote.toFavoriteCity(userEmail: email)
                    context.insert(newFavorite)
                    hasChanges = true
                }
            }
            
            if hasChanges {
                try context.save()
                fetchFavorites()
                print("✅ Synced favorites from Supabase")
            }
        } catch {
            print("❌ Failed to sync favorites: \(error)")
        }
    }
    
    /// Adds a city to favorites
    func addFavorite(name: String, country: String, latitude: Double, longitude: Double) {
        guard let context = modelContext else {
            print("⚠️ FavoritesService: ModelContext not configured")
            return
        }
        
        // Check if already favorited
        if isFavorite(name: name, country: country) {
            print("ℹ️ City already in favorites")
            return
        }
        
        let favorite = FavoriteCity(
            name: name,
            country: country,
            latitude: latitude,
            longitude: longitude,
            userEmail: currentUserEmail
        )
        
        context.insert(favorite)
        
        do {
            try context.save()
            fetchFavorites()
            print("✅ Added \(name) to favorites")
            
            // Sync to Supabase if logged in
            if currentUserEmail != nil {
                Task {
                    do {
                        try await repository.addFavorite(name: name, country: country, lat: latitude, lon: longitude)
                        print("✅ Added \(name) to Supabase")
                    } catch {
                        print("❌ Failed to add to Supabase: \(error)")
                    }
                }
            }
        } catch {
            print("❌ Failed to add favorite: \(error)")
        }
    }
    
    /// Removes a city from favorites
    func removeFavorite(name: String, country: String) {
        guard let context = modelContext else { return }
        
        if let favorite = favorites.first(where: { $0.name == name && $0.country == country }) {
            context.delete(favorite)
            
            do {
                try context.save()
                fetchFavorites()
                print("✅ Removed \(name) from favorites")
                
                // Remove from Supabase if logged in
                if currentUserEmail != nil {
                    Task {
                        do {
                            try await repository.removeFavorite(name: name, country: country)
                            print("✅ Removed \(name) from Supabase")
                        } catch {
                            print("❌ Failed to remove from Supabase: \(error)")
                        }
                    }
                }
            } catch {
                print("❌ Failed to remove favorite: \(error)")
            }
        }
    }
    
    /// Removes a favorite by its model
    func removeFavorite(_ favorite: FavoriteCity) {
        // Extract data before deletion because accessing it after might be unsafe
        let name = favorite.name
        let country = favorite.country
        
        removeFavorite(name: name, country: country)
    }
    
    /// Checks if a city is favorited
    func isFavorite(name: String, country: String) -> Bool {
        favorites.contains { $0.name == name && $0.country == country }
    }
    
    /// Toggles favorite status for a city
    func toggleFavorite(name: String, country: String, latitude: Double, longitude: Double) {
        if isFavorite(name: name, country: country) {
            removeFavorite(name: name, country: country)
        } else {
            addFavorite(name: name, country: country, latitude: latitude, longitude: longitude)
        }
    }
}
