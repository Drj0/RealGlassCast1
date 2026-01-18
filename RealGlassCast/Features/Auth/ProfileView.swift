//
//  ProfileView.swift
//  RealGlassCast
//
//  Created by Dheeraj on 18/01/26.
//
// cursor forgot to import auth causing errors

import SwiftUI
import Auth

/// User profile sheet with account info and logout
struct ProfileView: View {
    @ObservedObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showLogoutConfirmation: Bool = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Profile Header
                        profileHeader
                        
                        // Account Section
                        accountSection
                        
                        // Sign Out Button
                        signOutSection
                        
                        Spacer(minLength: 40)
                    }
                    .padding()
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
            .confirmationDialog(
                "Sign Out",
                isPresented: $showLogoutConfirmation,
                titleVisibility: .visible
            ) {
                Button("Sign Out", role: .destructive) {
                    Task {
                        await authViewModel.signOut()
                        dismiss()
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Are you sure you want to sign out?")
            }
        }
    }
    
    // MARK: - Profile Header
    
    private var profileHeader: some View {
        VStack(spacing: 16) {
            // Avatar
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: authViewModel.isGuest ? [.gray, .gray.opacity(0.7)] : [.blue, .purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 100, height: 100)
                
                Text(userInitials)
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.white)
            }
            .shadow(color: authViewModel.isGuest ? .gray.opacity(0.3) : .blue.opacity(0.3), radius: 10, y: 5)
            
            // Email or Guest Status
            if authViewModel.isGuest {
                Text("Guest User")
                    .font(.headline)
                    .foregroundColor(.secondary)
            } else if let email = authViewModel.user?.email {
                Text(email)
                    .font(.headline)
                    .foregroundColor(.primary)
            }
            
            // Member since
            if !authViewModel.isGuest, let createdAt = authViewModel.user?.createdAt {
                Text("Member since \(createdAt, format: .dateTime.month().year())")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.top, 20)
    }
    
    // MARK: - Guest Section
    
    private var guestSection: some View {
        VStack(spacing: 16) {
            // Info Card
            VStack(spacing: 12) {
                Image(systemName: "person.crop.circle.badge.exclamationmark")
                    .font(.system(size: 48))
                    .foregroundColor(.secondary)
                
                Text("You are not logged in")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text("Sign in or create an account to sync your settings and favorites across devices")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .padding(.vertical, 24)
            .frame(maxWidth: .infinity)
            .background(Color(.secondarySystemGroupedBackground))
            .cornerRadius(12)
            
            // Login/Signup Button
            Button(action: {
                HapticManager.shared.impact(style: .medium)
                withAnimation(.easeInOut(duration: 0.4)) {
                    authViewModel.exitGuestMode()
                }
                dismiss()
            }) {
                HStack {
                    Image(systemName: "person.badge.key.fill")
                    Text("Login / Sign Up")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(
                        colors: [.blue, .purple],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(12)
            }
        }
    }
    
    // MARK: - Account Section
    
    private var accountSection: some View {
        VStack(spacing: 0) {
            sectionHeader("Account")
            
            VStack(spacing: 0) {
                // Email Row
                accountRow(
                    icon: "envelope.fill",
                    iconColor: .blue,
                    title: "Email",
                    value: authViewModel.user?.email ?? "—"
                )
                
                Divider()
                    .padding(.leading, 56)
                
                // User ID Row
                accountRow(
                    icon: "person.text.rectangle.fill",
                    iconColor: .purple,
                    title: "User ID",
                    value: String(authViewModel.user?.id.uuidString.prefix(8) ?? "—") + "..."
                )
            }
            .background(Color(.secondarySystemGroupedBackground))
            .cornerRadius(12)
        }
    }
    
    private func sectionHeader(_ title: String) -> some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.secondary)
                .textCase(.uppercase)
            Spacer()
        }
        .padding(.horizontal, 4)
        .padding(.bottom, 8)
    }
    
    private func accountRow(icon: String, iconColor: Color, title: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(iconColor)
                .frame(width: 32, height: 32)
                .background(iconColor.opacity(0.15))
                .cornerRadius(8)
            
            Text(title)
                .foregroundColor(.primary)
            
            Spacer()
            
            Text(value)
                .foregroundColor(.secondary)
                .lineLimit(1)
                .truncationMode(.middle)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
    
    // MARK: - Sign Out Section
    
    private var signOutSection: some View {
        VStack(spacing: 0) {
            Button(action: {
                if authViewModel.isGuest {
                    HapticManager.shared.impact(style: .medium)
                    withAnimation {
                        authViewModel.exitGuestMode()
                    }
                    dismiss()
                } else {
                    showLogoutConfirmation = true
                }
            }) {
                HStack {
                    if authViewModel.isLoading {
                        ProgressView()
                            .scaleEffect(0.9)
                    } else {
                        Image(systemName: authViewModel.isGuest ? "person.badge.key.fill" : "rectangle.portrait.and.arrow.right")
                        Text(authViewModel.isGuest ? "Login / Sign Up" : "Sign Out")
                    }
                }
                .foregroundColor(authViewModel.isGuest ? .blue : .red)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color(.secondarySystemGroupedBackground))
                .cornerRadius(12)
            }
            .disabled(authViewModel.isLoading)
        }
    }
    
    // MARK: - Helpers
    
    private var userInitials: String {
        guard let email = authViewModel.user?.email else { return "?" }
        let components = email.components(separatedBy: "@")
        if let name = components.first, !name.isEmpty {
            return String(name.prefix(2)).uppercased()
        }
        return "?"
    }
}

// MARK: - Preview

#Preview {
    ProfileView(authViewModel: AuthViewModel.previewUnauthenticated())
}
