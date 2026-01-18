//
//  AuthView.swift
//  RealGlassCast
//
//  Created by Dheeraj on 18/01/26.
//

import SwiftUI

/// Glassmorphic authentication view with login/signup functionality
struct AuthView: View {
    @ObservedObject var authViewModel: AuthViewModel
    @FocusState private var focusedField: Field?
    @State private var showPassword: Bool = false
    @State private var showConfirmPassword: Bool = false
    
    enum Field: Hashable {
        case email, password, confirmPassword
    }
    
    var body: some View {
        ZStack {
            // Background Gradient
            backgroundGradient
            
            ScrollView {
                VStack(spacing: 32) {
                    Spacer(minLength: 60)
                    
                    // App Branding
                    brandingSection
                    
                    // Auth Form Card
                    authFormCard
                    
                    // Toggle Mode Link
                    toggleModeButton
                    
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 24)
            }
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }
    
    // MARK: - Background
    
    private var backgroundGradient: some View {
        LinearGradient(
            colors: [
                Color.blue.opacity(0.4),
                Color.purple.opacity(0.3),
                Color.pink.opacity(0.2),
                Color.orange.opacity(0.1)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
    
    // MARK: - Branding Section
    
    private var brandingSection: some View {
        VStack(spacing: 16) {
            // App Icon
            ZStack {
                Circle()
                    .fill(.ultraThinMaterial)
                    .frame(width: 100, height: 100)
                
                Image(systemName: "cloud.sun.fill")
                    .font(.system(size: 44))
                    .symbolRenderingMode(.multicolor)
            }
            .shadow(color: .black.opacity(0.1), radius: 10, y: 5)
            
            // App Name
            Text("RealGlassCast")
                .font(.system(size: 32, weight: .bold, design: .rounded))
            
            // Tagline
            Text("Your weather, beautifully")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }
    
    // MARK: - Auth Form Card
    
    // MARK: - Auth Form Card
    
    private var authFormCard: some View {
        GlassEffectContainer(cornerRadius: 24, opacity: 0.6) {
            VStack(spacing: 24) {
                // Header
                Text(authViewModel.isSignUpMode ? "Create Account" : "Welcome Back")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                // Form Fields
                VStack(spacing: 16) {
                    // Email Field
                    VStack(alignment: .leading, spacing: 6) {
                        emailField
                        
                        if let emailError = authViewModel.emailValidationError {
                            Text(emailError)
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    }
                    
                    // Password Field
                    VStack(alignment: .leading, spacing: 6) {
                        passwordField
                        
                        if let passwordError = authViewModel.passwordValidationError {
                            Text(passwordError)
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    }
                    
                    // Confirm Password (Sign Up only)
                    if authViewModel.isSignUpMode {
                        VStack(alignment: .leading, spacing: 6) {
                            confirmPasswordField
                            
                            if let confirmError = authViewModel.confirmPasswordError {
                                Text(confirmError)
                                    .font(.caption)
                                    .foregroundColor(.red)
                            }
                        }
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                }
                .animation(.easeInOut(duration: 0.25), value: authViewModel.isSignUpMode)
                
                // Error Message
                if let error = authViewModel.error {
                    errorView(error)
                }
                
                // Submit Button
                submitButton
            }
        }
        .padding(.horizontal)
        .shadow(color: .black.opacity(0.1), radius: 20, y: 10)
    }
    
    // MARK: - Form Fields
    
    private var emailField: some View {
        HStack(spacing: 12) {
            Image(systemName: "envelope.fill")
                .foregroundColor(.secondary)
                .frame(width: 24)
            
            TextField("Email", text: $authViewModel.email)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .focused($focusedField, equals: .email)
                .submitLabel(.next)
                .onSubmit {
                    focusedField = .password
                }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(focusedField == .email ? Color.blue : Color.white.opacity(0.2), lineWidth: 1)
        )
    }
    
    private var passwordField: some View {
        HStack(spacing: 12) {
            Image(systemName: "lock.fill")
                .foregroundColor(.secondary)
                .frame(width: 24)
            
            Group {
                if showPassword {
                    TextField("Password", text: $authViewModel.password)
                } else {
                    SecureField("Password", text: $authViewModel.password)
                }
            }
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .focused($focusedField, equals: .password)
            .submitLabel(authViewModel.isSignUpMode ? .next : .go)
            .onSubmit {
                if authViewModel.isSignUpMode {
                    focusedField = .confirmPassword
                } else {
                    Task { await authViewModel.signIn() }
                }
            }
            
            Button(action: { 
                HapticManager.shared.selection()
                showPassword.toggle() 
            }) {
                Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(focusedField == .password ? Color.blue : Color.white.opacity(0.2), lineWidth: 1)
        )
    }
    
    private var confirmPasswordField: some View {
        HStack(spacing: 12) {
            Image(systemName: "lock.shield.fill")
                .foregroundColor(.secondary)
                .frame(width: 24)
            
            Group {
                if showConfirmPassword {
                    TextField("Confirm Password", text: $authViewModel.confirmPassword)
                } else {
                    SecureField("Confirm Password", text: $authViewModel.confirmPassword)
                }
            }
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .focused($focusedField, equals: .confirmPassword)
            .submitLabel(.go)
            .onSubmit {
                Task { await authViewModel.signUp() }
            }
            
            Button(action: { 
                HapticManager.shared.selection()
                showConfirmPassword.toggle() 
            }) {
                Image(systemName: showConfirmPassword ? "eye.slash.fill" : "eye.fill")
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(focusedField == .confirmPassword ? Color.blue : Color.white.opacity(0.2), lineWidth: 1)
        )
    }
    
    // MARK: - Error View
    
    private func errorView(_ error: AuthError) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.red)
            
            Text(error.localizedDescription)
                .font(.caption)
                .foregroundColor(.red)
            
            Spacer()
            
            Button(action: { 
                HapticManager.shared.impact(style: .light)
                authViewModel.dismissError() 
            }) {
                Image(systemName: "xmark")
                    .font(.caption)
                    .foregroundColor(.red)
            }
        }
        .padding(12)
        .background(Color.red.opacity(0.1))
        .cornerRadius(8)
    }
    
    // MARK: - Submit Button
    
    private var submitButton: some View {
        Button(action: {
            HapticManager.shared.impact(style: .medium)
            Task {
                if authViewModel.isSignUpMode {
                    await authViewModel.signUp()
                } else {
                    await authViewModel.signIn()
                }
            }
        }) {
            HStack(spacing: 8) {
                if authViewModel.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.9)
                } else {
                    Text(authViewModel.isSignUpMode ? "Create Account" : "Sign In")
                        .fontWeight(.semibold)
                    
                    Image(systemName: "arrow.right")
                }
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                LinearGradient(
                    colors: authViewModel.isFormValid
                        ? [Color.blue, Color.purple]
                        : [Color.gray.opacity(0.5), Color.gray.opacity(0.3)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(14)
            .shadow(color: authViewModel.isFormValid ? Color.blue.opacity(0.4) : .clear, radius: 8, y: 4)
        }
        .disabled(!authViewModel.isFormValid || authViewModel.isLoading)
        .animation(.easeInOut(duration: 0.2), value: authViewModel.isFormValid)
    }
    
    // MARK: - Toggle Mode
    
    private var toggleModeButton: some View {
        VStack(spacing: 20) {
            HStack(spacing: 4) {
                Text(authViewModel.isSignUpMode ? "Already have an account?" : "Don't have an account?")
                    .foregroundColor(.secondary)
                
                Button(action: {
                    HapticManager.shared.selection()
                    withAnimation(.easeInOut(duration: 0.3)) {
                        authViewModel.toggleMode()
                    }
                }) {
                    Text(authViewModel.isSignUpMode ? "Sign In" : "Sign Up")
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                }
            }
            .font(.subheadline)
            
            // Guest Mode Divider
            HStack {
                Rectangle()
                    .fill(Color.white.opacity(0.3))
                    .frame(height: 1)
                Text("or")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Rectangle()
                    .fill(Color.white.opacity(0.3))
                    .frame(height: 1)
            }
            .padding(.horizontal, 40)
            
            // Continue as Guest Button
            Button(action: {
                HapticManager.shared.impact(style: .medium)
                authViewModel.continueAsGuest()
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "person.fill.questionmark")
                    Text("Continue as Guest")
                }
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(.ultraThinMaterial)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.white.opacity(0.3), lineWidth: 1)
                )
            }
        }
    }
}

// MARK: - Preview

#Preview("Sign In") {
    AuthView(authViewModel: AuthViewModel.previewUnauthenticated())
}

#Preview("Sign Up") {
    let vm = AuthViewModel.previewUnauthenticated()
    vm.isSignUpMode = true
    return AuthView(authViewModel: vm)
}
