//
//  AuthError.swift
//  RealGlassCast
//
//  Created by Dheeraj on 18/01/26.
//

import Foundation

/// Typed errors for authentication operations
enum AuthError: LocalizedError {
    case invalidCredentials
    case emailAlreadyInUse
    case weakPassword
    case invalidEmail
    case networkError(Error)
    case sessionExpired
    case userNotFound
    case signOutFailed
    case unknown(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidCredentials:
            return "Invalid email or password. Please try again."
        case .emailAlreadyInUse:
            return "This email is already registered. Try signing in instead."
        case .weakPassword:
            return "Password must be at least 6 characters long."
        case .invalidEmail:
            return "Please enter a valid email address."
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .sessionExpired:
            return "Your session has expired. Please sign in again."
        case .userNotFound:
            return "No account found with this email."
        case .signOutFailed:
            return "Failed to sign out. Please try again."
        case .unknown(let message):
            return message.isEmpty ? "An unexpected error occurred." : message
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .invalidCredentials:
            return "Check your email and password, then try again."
        case .emailAlreadyInUse:
            return "Use the Sign In option if you already have an account."
        case .weakPassword:
            return "Use a stronger password with at least 6 characters."
        case .invalidEmail:
            return "Make sure your email is formatted correctly."
        case .networkError:
            return "Check your internet connection and try again."
        case .sessionExpired, .userNotFound:
            return "Please sign in with your credentials."
        case .signOutFailed:
            return "Restart the app if the problem persists."
        case .unknown:
            return "Please try again later."
        }
    }
}
