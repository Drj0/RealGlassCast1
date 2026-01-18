//
//  SupabaseClient.swift
//  RealGlassCast
//
//  Created by Dheeraj on 18/01/26.
//

import Foundation
import Auth

/// UserDefaults-based storage for Auth session persistence
final class AuthKeychain: AuthLocalStorage, @unchecked Sendable {
    private let userDefaults = UserDefaults.standard
    private let prefix = "com.realglasscast.auth."
    
    func store(key: String, value: Data) throws {
        let fullKey = prefix + key
        userDefaults.set(value, forKey: fullKey)
        userDefaults.synchronize()  // Force immediate save
        print("🔐 [AuthKeychain] Stored \(value.count) bytes for key: \(key)")
    }
    
    func retrieve(key: String) throws -> Data? {
        let fullKey = prefix + key
        let data = userDefaults.data(forKey: fullKey)
        print("🔐 [AuthKeychain] Retrieved \(data?.count ?? 0) bytes for key: \(key)")
        return data
    }
    
    func remove(key: String) throws {
        let fullKey = prefix + key
        userDefaults.removeObject(forKey: fullKey)
        userDefaults.synchronize()
        print("🔐 [AuthKeychain] Removed key: \(key)")
    }
}

import Auth
import PostgREST

/// Singleton Supabase client providing thread-safe access to Supabase services
@MainActor
final class SupabaseManager {
    
    /// Shared singleton instance
    static let shared = SupabaseManager()
    
    /// The configured Auth client
    let auth: AuthClient
    
    /// The configured PostgREST client for database access
    let database: PostgrestClient
    
    private init() {
        auth = AuthClient(
            url: Secrets.supabaseURL.appendingPathComponent("auth/v1"),
            headers: [
                "apikey": Secrets.supabaseKey,
                "Authorization": "Bearer \(Secrets.supabaseKey)"
            ],
            localStorage: AuthKeychain()
        )
        
        database = PostgrestClient(
            url: Secrets.supabaseURL.appendingPathComponent("rest/v1"),
            headers: [
                "apikey": Secrets.supabaseKey,
                "Authorization": "Bearer \(Secrets.supabaseKey)"
            ]
        )
    }
    
    /// Returns a PostgREST client with the current user's auth token (if logged in)
    func authenticatedDatabase() async -> PostgrestClient {
        var headers = [
            "apikey": Secrets.supabaseKey,
            "Authorization": "Bearer \(Secrets.supabaseKey)"
        ]
        
        // Add user token if session exists
        if let session = try? await auth.session {
            headers["Authorization"] = "Bearer \(session.accessToken)"
        }
        
        return PostgrestClient(
            url: Secrets.supabaseURL.appendingPathComponent("rest/v1"),
            headers: headers
        )
    }
}
