//
//  AuthEvent.swift
//  RealGlassCast
//
//  Created by Dheeraj on 18/01/26.
//

import Foundation
import SwiftData

/// SwiftData model to track user authentication events
@Model
final class AuthEvent {
    var id: UUID
    var userEmail: String
    var eventType: String
    var timestamp: Date
    var deviceInfo: String?
    
    init(
        id: UUID = UUID(),
        userEmail: String,
        eventType: AuthEventType,
        timestamp: Date = Date(),
        deviceInfo: String? = nil
    ) {
        self.id = id
        self.userEmail = userEmail
        self.eventType = eventType.rawValue
        self.timestamp = timestamp
        self.deviceInfo = deviceInfo
    }
}

/// Types of authentication events
enum AuthEventType: String, Codable {
    case login = "login"
    case logout = "logout"
    case signUp = "signup"
    case sessionRestored = "session_restored"
    case sessionExpired = "session_expired"
}

/// Extension for computed properties
extension AuthEvent {
    var type: AuthEventType? {
        AuthEventType(rawValue: eventType)
    }
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: timestamp)
    }
}
