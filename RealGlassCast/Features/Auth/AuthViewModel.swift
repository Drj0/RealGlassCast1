//
//  AuthViewModel.swift
//  RealGlassCast
//
//  Created by Dheeraj on 18/01/26.
//

import Foundation
import SwiftUI
import Combine
import Auth

/// Observable auth state manager following MVVM pattern
@MainActor
class AuthViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var user: User?
    @Published var isLoading: Bool = false
    @Published var error: AuthError?
    @Published var authState: AuthState = .unknown
    @Published var isGuest: Bool = false
    
    // Form fields
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var confirmPassword: String = ""
    @Published var isSignUpMode: Bool = false
    
    // MARK: - Computed Properties
    
    var isAuthenticated: Bool {
        user != nil
    }
    
    var isFormValid: Bool {
        let emailValid = isValidEmail(email)
        let passwordValid = password.count >= 6
        
        if isSignUpMode {
            return emailValid && passwordValid && password == confirmPassword
        }
        return emailValid && passwordValid
    }
    
    var emailValidationError: String? {
        guard !email.isEmpty else { return nil }
        return isValidEmail(email) ? nil : "Invalid email format"
    }
    
    var passwordValidationError: String? {
        guard !password.isEmpty else { return nil }
        return password.count >= 6 ? nil : "Minimum 6 characters"
    }
    
    var confirmPasswordError: String? {
        guard isSignUpMode, !confirmPassword.isEmpty else { return nil }
        return password == confirmPassword ? nil : "Passwords don't match"
    }
    
    // MARK: - Private Properties
    
    private let authService = AuthService.shared
    private var authStateTask: Task<Void, Never>?
    
    // MARK: - Auth State Enum
    
    enum AuthState: Equatable {
        case unknown
        case authenticated
        case guest
        case unauthenticated
    }
    
    // MARK: - Initialization
    
    init() {
        Task {
            await restoreSession()
        }
    }
    
    deinit {
        authStateTask?.cancel()
    }
    
    // MARK: - Session Restoration
    
    /// Attempts to restore an existing session on app launch
    func restoreSession() async {
        isLoading = true
        
        if let currentUser = await authService.getCurrentUser() {
            user = currentUser
            authState = .authenticated
            
            // Log session restored event
            if let email = currentUser.email {
                AuthEventLogger.shared.logSessionRestored(email: email)
            }
        } else {
            user = nil
            authState = .unauthenticated
        }
        
        isLoading = false
    }
    
    // MARK: - Sign Up
    
    /// Creates a new user account
    func signUp() async {
        guard isFormValid else {
            if !isValidEmail(email) {
                error = .invalidEmail
            } else if password.count < 6 {
                error = .weakPassword
            }
            return
        }
        
        isLoading = true
        error = nil
        
        do {
            let newUser = try await authService.signUp(email: email, password: password)
            user = newUser
            authState = .authenticated
            
            // Log signup event
            if let userEmail = newUser.email {
                AuthEventLogger.shared.logSignUp(email: userEmail)
            }
            
            clearForm()
        } catch let authError as AuthError {
            self.error = authError
        } catch {
            self.error = .unknown(error.localizedDescription)
        }
        
        isLoading = false
    }
    
    // MARK: - Sign In
    
    /// Authenticates with email and password
    func signIn() async {
        guard isFormValid else {
            if !isValidEmail(email) {
                error = .invalidEmail
            } else if password.count < 6 {
                error = .weakPassword
            }
            return
        }
        
        isLoading = true
        error = nil
        
        do {
            let session = try await authService.signIn(email: email, password: password)
            user = session.user
            authState = .authenticated
            
            // Log login event
            if let userEmail = session.user.email {
                AuthEventLogger.shared.logLogin(email: userEmail)
            }
            
            clearForm()
        } catch let authError as AuthError {
            self.error = authError
        } catch {
            self.error = .unknown(error.localizedDescription)
        }
        
        isLoading = false
    }
    
    // MARK: - Sign Out
    
    /// Signs out the current user
    func signOut() async {
        isLoading = true
        error = nil
        
        // Capture email before signout
        let userEmail = user?.email
        
        do {
            // Only call signOut if not a guest
            if !isGuest {
                try await authService.signOut()
                
                // Log logout event
                if let email = userEmail {
                    AuthEventLogger.shared.logLogout(email: email)
                }
            } else {
                // Log guest logout
                AuthEventLogger.shared.logLogout(email: "guest@local")
            }
            
            user = nil
            isGuest = false
            authState = .unauthenticated
        } catch let authError as AuthError {
            self.error = authError
        } catch {
            self.error = .unknown(error.localizedDescription)
        }
        
        isLoading = false
    }
    
    // MARK: - Guest Mode
    
    /// Continues as a guest user without authentication
    func continueAsGuest() {
        isGuest = true
        authState = .guest
        clearForm()
        
        // Log guest login event
        AuthEventLogger.shared.logLogin(email: "guest@local")
    }
    
    /// Exits guest mode and returns to login screen
    func exitGuestMode() {
        isGuest = false
        authState = .unauthenticated
        
        // Log guest logout event
        AuthEventLogger.shared.logLogout(email: "guest@local")
    }
    
    // MARK: - Helper Methods
    
    /// Clears the form fields after successful auth
    func clearForm() {
        email = ""
        password = ""
        confirmPassword = ""
        error = nil
    }
    
    /// Toggles between sign in and sign up modes
    func toggleMode() {
        isSignUpMode.toggle()
        error = nil
        password = ""
        confirmPassword = ""
    }
    
    /// Dismisses any displayed error
    func dismissError() {
        error = nil
    }
    
    /// Validates email format
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = #"^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#
        return email.range(of: emailRegex, options: .regularExpression) != nil
    }
}

// MARK: - Preview Helpers

extension AuthViewModel {
    /// Creates a mock ViewModel for previews (unauthenticated)
    @MainActor
    static func previewUnauthenticated() -> AuthViewModel {
        let viewModel = AuthViewModel()
        viewModel.authState = .unauthenticated
        viewModel.isLoading = false
        return viewModel
    }
    
    /// Creates a mock ViewModel for previews (loading)
    @MainActor
    static func previewLoading() -> AuthViewModel {
        let viewModel = AuthViewModel()
        viewModel.authState = .unknown
        viewModel.isLoading = true
        return viewModel
    }
}
