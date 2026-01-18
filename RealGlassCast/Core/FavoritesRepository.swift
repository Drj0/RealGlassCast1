import Foundation
import PostgREST

struct RemoteFavoriteCity: Codable, Identifiable {
    let id: UUID
    let city_name: String
    let country: String? // Added column, might be null for old rows
    let lat: Double
    let lon: Double
    let created_at: Date
    
    // Helper to map to local model
    func toFavoriteCity(userEmail: String?) -> FavoriteCity {
        FavoriteCity(
            name: city_name,
            country: country ?? "Unknown",
            latitude: lat,
            longitude: lon,
            userEmail: userEmail
        )
    }
}

struct CreateRemoteFavoriteCity: Codable {
    let city_name: String
    let country: String
    let lat: Double
    let lon: Double
}

class FavoritesRepository {
    
    private func getClient() async -> PostgrestClient {
        await SupabaseManager.shared.authenticatedDatabase()
    }
    
    func fetchFavorites() async throws -> [RemoteFavoriteCity] {
        let client = await getClient()
        return try await client
            .from("favorite_cities")
            .select()
            .execute()
            .value
    }
    
    func addFavorite(name: String, country: String, lat: Double, lon: Double) async throws {
        let client = await getClient()
        let newFavorite = CreateRemoteFavoriteCity(
            city_name: name,
            country: country,
            lat: lat,
            lon: lon
        )
        
        try await client
            .from("favorite_cities")
            .insert(newFavorite)
            .execute()
    }
    
    func removeFavorite(name: String, country: String) async throws {
        let client = await getClient()
        try await client
            .from("favorite_cities")
            .delete()
            .eq("city_name", value: name)
            //.eq("country", value: country) // Ignoring country for now to be safe, but ideally should match
            .execute()
    }
}
