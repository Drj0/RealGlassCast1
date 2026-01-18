//
//  AuthService.swift
//  RealGlassCast
//
//  Created by Dheeraj on 18/01/26.
//

import Foundation
import Auth

/// Actor-based authentication service for thread-safe auth operations
actor AuthService {
    
    /// Shared singleton instance
    static let shared = AuthService()
    
    private var authClient: AuthClient {
        get async {
            await MainActor.run { SupabaseManager.shared.auth }
        }
    }
    
    private init() {}
    
    // MARK: - Sign Up
    
    /// Creates a new user account with email and password
    /// - Parameters:
    ///   - email: User's email address
    ///   - password: User's chosen password (min 6 characters)
    /// - Returns: The authenticated user
    /// - Throws: AuthError if signup fails
    func signUp(email: String, password: String) async throws -> User {
        do {
            let authClient = await self.authClient
            let response = try await authClient.signUp(
                email: email,
                password: password
            )
            
            // Store session if available
            if let session = response.session {
                await Self.storeSession(session)
            }
            
            return response.user
        } catch let error as AuthError {
            throw error
        } catch {
            throw mapSupabaseError(error)
        }
    }
    
    // MARK: - Sign In
    
    /// Authenticates an existing user with email and password
    /// - Parameters:
    ///   - email: User's email address
    ///   - password: User's password
    /// - Returns: The authenticated session
    /// - Throws: AuthError if authentication fails
    func signIn(email: String, password: String) async throws -> Session {
        do {
            let authClient = await self.authClient
            let session = try await authClient.signIn(
                email: email,
                password: password
            )
            
            // Manually store session for persistence
            await Self.storeSession(session)
            
            return session
        } catch let error as AuthError {
            throw error
        } catch {
            throw mapSupabaseError(error)
        }
    }
    
    // MARK: - Manual Session Storage
    
    private static let sessionKey = "com.realglasscast.session"
    
    /// Manually stores the session to UserDefaults
    @MainActor
    static func storeSession(_ session: Session) {
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(session)
            UserDefaults.standard.set(data, forKey: sessionKey)
            UserDefaults.standard.synchronize()
            print("✅ [AuthService] Session stored successfully")
        } catch {
            print("❌ [AuthService] Failed to store session: \(error)")
        }
    }
    
    /// Retrieves the stored session from UserDefaults
    @MainActor
    static func retrieveStoredSession() -> Session? {
        guard let data = UserDefaults.standard.data(forKey: sessionKey) else {
            print("ℹ️ [AuthService] No stored session found")
            return nil
        }
        
        do {
            let decoder = JSONDecoder()
            let session = try decoder.decode(Session.self, from: data)
            print("✅ [AuthService] Session retrieved successfully")
            return session
        } catch {
            print("❌ [AuthService] Failed to decode session: \(error)")
            return nil
        }
    }
    
    /// Clears the stored session
    @MainActor
    static func clearStoredSession() {
        UserDefaults.standard.removeObject(forKey: sessionKey)
        UserDefaults.standard.synchronize()
        print("✅ [AuthService] Session cleared")
    }
    
    // MARK: - Sign Out
    
    /// Signs out the current user and clears the session
    /// - Throws: AuthError if sign out fails
    func signOut() async throws {
        do {
            let authClient = await self.authClient
            try await authClient.signOut()
            
            // Clear stored session
            await Self.clearStoredSession()
        } catch {
            throw AuthError.signOutFailed
        }
    }
    
    // MARK: - Session Management
    
    /// Gets the current authenticated session, if any
    /// Attempts to restore from manual storage first, then SDK
    /// - Returns: The current session or nil if not authenticated
    nonisolated func getCurrentSession() async -> Session? {
        // First check our manual storage
        let storedSession: Session? = await MainActor.run { Self.retrieveStoredSession() }
        
        if let session = storedSession {
            // Validate the session is still usable
            let expirationDate = Date(timeIntervalSince1970: session.expiresAt)
            if expirationDate > Date() {
                return session
            } else {
                // Session expired, try to refresh
                do {
                    let authClient = await MainActor.run { SupabaseManager.shared.auth }
                    let refreshedSession = try await authClient.refreshSession(refreshToken: session.refreshToken)
                    await Self.storeSession(refreshedSession)
                    return refreshedSession
                } catch {
                    // Refresh failed, clear stored session
                    await MainActor.run { Self.clearStoredSession() }
                    return nil
                }
            }
        }
        
        // Fall back to SDK session check
        do {
            let authClient = await MainActor.run { SupabaseManager.shared.auth }
            
            if let session = try? await authClient.session {
                return session
            }
            
            let refreshedSession = try await authClient.refreshSession()
            return refreshedSession
        } catch {
            return nil
        }
    }
    
    /// Gets the current authenticated user, if any
    /// - Returns: The current user or nil if not authenticated
    nonisolated func getCurrentUser() async -> User? {
        await getCurrentSession()?.user
    }
    
    /// Refreshes the current session if needed
    /// - Returns: The refreshed session
    /// - Throws: AuthError if refresh fails
    func refreshSession() async throws -> Session {
        do {
            let authClient = await self.authClient
            return try await authClient.refreshSession()
        } catch {
            throw AuthError.sessionExpired
        }
    }
    
    // MARK: - Error Mapping
    
    /// Maps Supabase errors to typed AuthError
    private func mapSupabaseError(_ error: Error) -> AuthError {
        let errorMessage = error.localizedDescription.lowercased()
        
        if errorMessage.contains("invalid login credentials") ||
           errorMessage.contains("invalid credentials") {
            return .invalidCredentials
        }
        
        if errorMessage.contains("already registered") ||
           errorMessage.contains("already in use") ||
           errorMessage.contains("user already exists") {
            return .emailAlreadyInUse
        }
        
        if errorMessage.contains("password") &&
           (errorMessage.contains("short") || errorMessage.contains("weak") || errorMessage.contains("at least")) {
            return .weakPassword
        }
        
        if errorMessage.contains("email") &&
           (errorMessage.contains("invalid") || errorMessage.contains("format")) {
            return .invalidEmail
        }
        
        if errorMessage.contains("network") ||
           errorMessage.contains("connection") ||
           errorMessage.contains("offline") {
            return .networkError(error)
        }
        
        if errorMessage.contains("not found") ||
           errorMessage.contains("no user") {
            return .userNotFound
        }
        
        if errorMessage.contains("expired") ||
           errorMessage.contains("refresh") {
            return .sessionExpired
        }
        
        return .unknown(error.localizedDescription)
    }
}

