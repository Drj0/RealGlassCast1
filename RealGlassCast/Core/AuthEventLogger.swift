//
//  AuthEventLogger.swift
//  RealGlassCast
//
//  Created by Dheeraj on 18/01/26.
//

import Foundation
import SwiftData
import UIKit

/// Service for logging authentication events to SwiftData
@MainActor
final class AuthEventLogger {
    
    /// Shared singleton instance
    static let shared = AuthEventLogger()
    
    private var modelContext: ModelContext?
    
    private init() {}
    
    /// Configures the logger with a model context
    func configure(with context: ModelContext) {
        self.modelContext = context
    }
    
    /// Logs a login event
    func logLogin(email: String) {
        logEvent(type: .login, email: email)
    }
    
    /// Logs a logout event
    func logLogout(email: String) {
        logEvent(type: .logout, email: email)
    }
    
    /// Logs a signup event
    func logSignUp(email: String) {
        logEvent(type: .signUp, email: email)
    }
    
    /// Logs a session restored event
    func logSessionRestored(email: String) {
        logEvent(type: .sessionRestored, email: email)
    }
    
    /// Logs a session expired event
    func logSessionExpired(email: String) {
        logEvent(type: .sessionExpired, email: email)
    }
    
    /// Internal method to create and save an auth event
    private func logEvent(type: AuthEventType, email: String) {
        guard let context = modelContext else {
            print("⚠️ AuthEventLogger: ModelContext not configured")
            return
        }
        
        let event = AuthEvent(
            userEmail: email,
            eventType: type,
            deviceInfo: getDeviceInfo()
        )
        
        context.insert(event)
        
        do {
            try context.save()
            print("✅ AuthEvent logged: \(type.rawValue) for \(email)")
        } catch {
            print("❌ Failed to save AuthEvent: \(error)")
        }
    }
    
    /// Fetches all auth events, sorted by most recent first
    func fetchAllEvents() -> [AuthEvent] {
        guard let context = modelContext else { return [] }
        
        let descriptor = FetchDescriptor<AuthEvent>(
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )
        
        do {
            return try context.fetch(descriptor)
        } catch {
            print("❌ Failed to fetch AuthEvents: \(error)")
            return []
        }
    }
    
    /// Fetches events for a specific user
    func fetchEvents(for email: String) -> [AuthEvent] {
        guard let context = modelContext else { return [] }
        
        let predicate = #Predicate<AuthEvent> { event in
            event.userEmail == email
        }
        
        let descriptor = FetchDescriptor<AuthEvent>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )
        
        do {
            return try context.fetch(descriptor)
        } catch {
            print("❌ Failed to fetch AuthEvents for user: \(error)")
            return []
        }
    }
    
    /// Gets basic device info for logging
    private func getDeviceInfo() -> String {
        let device = UIDevice.current
        return "\(device.model) - \(device.systemName) \(device.systemVersion)"
    }
}
