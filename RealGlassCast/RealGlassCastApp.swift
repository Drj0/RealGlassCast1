//
//  RealGlassCastApp.swift
//  RealGlassCast
//
//  Created by Dheeraj on 18/01/26.
//

import SwiftUI
import SwiftData
import Auth

@main
struct RealGlassCastApp: App {
    @StateObject private var weatherViewModel = WeatherViewModel()
    @StateObject private var authViewModel = AuthViewModel()
    @StateObject private var settingsViewModel = SettingsViewModel()
    
    /// SwiftData model container for app data
    let modelContainer: ModelContainer
    
    init() {
        do {
            modelContainer = try ModelContainer(for: AuthEvent.self, FavoriteCity.self)
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(weatherViewModel)
                .environmentObject(authViewModel)
                .environmentObject(settingsViewModel)
                .environmentObject(FavoritesService.shared)
                .modelContainer(modelContainer)
                .onAppear {
                    // Configure services with the model context
                    let context = modelContainer.mainContext
                    AuthEventLogger.shared.configure(with: context)
                    FavoritesService.shared.configure(with: context)
                    
                    // Set current user for favorites
                    FavoritesService.shared.setCurrentUser(email: authViewModel.user?.email)
                }
                .onChange(of: authViewModel.user) { _, newUser in
                    // Update favorites when user changes
                    FavoritesService.shared.setCurrentUser(email: newUser?.email)
                }
        }
    }
}


/// Root view that shows auth or main content based on auth state
struct RootView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var settingsViewModel: SettingsViewModel
    
    var body: some View {
        Group {
            switch authViewModel.authState {
            case .unknown:
                // Loading state while checking session
                ZStack {
                    LinearGradient(
                        colors: [.blue.opacity(0.3), .purple.opacity(0.2)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .ignoresSafeArea()
                    
                    VStack(spacing: 20) {
                        ProgressView()
                            .scaleEffect(1.5)
                        Text("Loading...")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                
            case .unauthenticated:
                AuthView(authViewModel: authViewModel)
                    .transition(.opacity.combined(with: .scale(scale: 0.95)))
                
            case .authenticated, .guest:
                ContentView()
                    .transition(.opacity.combined(with: .scale(scale: 0.95)))
            }
        }
        .animation(.easeInOut(duration: 0.5), value: authViewModel.authState)
        .preferredColorScheme(settingsViewModel.preferredColorScheme)
    }
}


