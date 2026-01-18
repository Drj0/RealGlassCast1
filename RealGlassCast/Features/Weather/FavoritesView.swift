//
//  FavoritesView.swift
//  RealGlassCast
//
//  Created by Dheeraj on 18/01/26.
//

import SwiftUI

/// Sheet view displaying saved favorite cities with current temperatures
struct FavoritesView: View {
    @EnvironmentObject var favoritesService: FavoritesService
    @EnvironmentObject var weatherViewModel: WeatherViewModel
    @EnvironmentObject var settingsViewModel: SettingsViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    
    /// Cache for city temperatures (city ID -> temperature in Celsius)
    @State private var temperatures: [UUID: Double] = [:]
    @State private var loadingIds: Set<UUID> = []
    
    var body: some View {
        ZStack {
            backgroundGradient
            
            VStack(alignment: .leading, spacing: 0) {
                headerSection
                
                if favoritesService.favorites.isEmpty {
                    emptyState
                } else {
                    favoritesList
                }
            }
        }
        .onAppear {
            fetchAllTemperatures()
        }
    }
    
    // MARK: - Fetch Temperatures using WeatherService
    
    private func fetchAllTemperatures() {
        for favorite in favoritesService.favorites {
            // Skip if already loaded
            if temperatures[favorite.id] != nil { continue }
            
            loadingIds.insert(favorite.id)
            
            Task {
                do {
                    let weather = try await WeatherService.shared.fetchCurrentWeather(
                        latitude: favorite.latitude,
                        longitude: favorite.longitude
                    )
                    
                    await MainActor.run {
                        withAnimation(.easeOut(duration: 0.25)) {
                            temperatures[favorite.id] = weather.main.temp
                            loadingIds.remove(favorite.id)
                        }
                    }
                } catch {
                    print("❌ Failed to fetch temp for \(favorite.name): \(error)")
                    await MainActor.run {
                        loadingIds.remove(favorite.id)
                    }
                }
            }
        }
    }
    
    // MARK: - Background
    
    private var backgroundGradient: some View {
        ZStack {
            Color(.systemBackground)
                .ignoresSafeArea()
            
            RadialGradient(
                colors: colorScheme == .dark
                    ? [Color.purple.opacity(0.2), Color.clear]
                    : [Color.blue.opacity(0.08), Color.clear],
                center: .bottomLeading,
                startRadius: 50,
                endRadius: 400
            )
            .ignoresSafeArea()
            
            RadialGradient(
                colors: colorScheme == .dark
                    ? [Color.blue.opacity(0.15), Color.clear]
                    : [Color.purple.opacity(0.05), Color.clear],
                center: .topTrailing,
                startRadius: 20,
                endRadius: 300
            )
            .ignoresSafeArea()
        }
    }
    
    // MARK: - Header
    
    private var headerSection: some View {
        HStack {
            Text("Saved Cities")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.primary)
            
            Spacer()
            
            Button(action: {
                HapticManager.shared.impact(style: .light)
                dismiss()
            }) {
                Text("Done")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.accentColor)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(
                        Capsule()
                            .fill(Color.accentColor.opacity(0.15))
                    )
                    .overlay(
                        Capsule()
                            .strokeBorder(Color.accentColor.opacity(0.3), lineWidth: 1)
                    )
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 20)
        .padding(.bottom, 32)
    }
    
    // MARK: - Empty State
    
    private var emptyState: some View {
        VStack(spacing: 24) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(Color.accentColor.opacity(0.1))
                    .frame(width: 100, height: 100)
                
                Image(systemName: "heart.slash")
                    .font(.system(size: 40))
                    .foregroundColor(.accentColor.opacity(0.5))
            }
            
            VStack(spacing: 8) {
                Text("No Saved Cities")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text("Tap the heart icon on any city\nto save it here")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Favorites List
    
    private var favoritesList: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: 12) {
                ForEach(favoritesService.favorites, id: \.id) { favorite in
                    FavoriteCityRow(
                        favorite: favorite,
                        formattedTemp: formattedTemperature(for: favorite.id),
                        isLoading: loadingIds.contains(favorite.id)
                    ) {
                        HapticManager.shared.impact(style: .medium)
                        Task {
                            await weatherViewModel.fetchWeatherAndForecast(
                                latitude: favorite.latitude,
                                longitude: favorite.longitude
                            )
                            dismiss()
                        }
                    } onDelete: {
                        HapticManager.shared.notification(type: .success)
                        withAnimation(.easeOut(duration: 0.25)) {
                            favoritesService.removeFavorite(favorite)
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
    }
    
    private func formattedTemperature(for id: UUID) -> String? {
        guard let temp = temperatures[id] else { return nil }
        return settingsViewModel.format(temp)
    }
}

// MARK: - Favorite City Row

struct FavoriteCityRow: View {
    @Environment(\.colorScheme) private var colorScheme
    let favorite: FavoriteCity
    let formattedTemp: String?
    let isLoading: Bool
    let onTap: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Temperature Display
                ZStack {
                    Circle()
                        .fill(Color.accentColor.opacity(0.15))
                        .frame(width: 56, height: 56)
                    
                    Circle()
                        .strokeBorder(Color.accentColor.opacity(0.4), lineWidth: 1.5)
                        .frame(width: 56, height: 56)
                    
                    if isLoading {
                        ProgressView()
                            .scaleEffect(0.8)
                    } else if let temp = formattedTemp {
                        Text(temp)
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(.accentColor)
                            .minimumScaleFactor(0.7)
                    } else {
                        Text("--")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.secondary)
                    }
                }
                
                // City Info
                VStack(alignment: .leading, spacing: 2) {
                    Text(favorite.name)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    Text(favorite.country)
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                        .tracking(0.5)
                }
                
                Spacer()
                
                // Delete Button
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .font(.system(size: 16))
                        .foregroundColor(.secondary.opacity(0.6))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .background(
                Capsule()
                    .fill(Color(.secondarySystemBackground))
            )
            .overlay(
                Capsule()
                    .strokeBorder(
                        LinearGradient(
                            colors: colorScheme == .dark
                                ? [Color.white.opacity(0.15), Color.white.opacity(0.05), Color.clear]
                                : [Color.black.opacity(0.05), Color.black.opacity(0.02), Color.clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    FavoritesView()
        .environmentObject(FavoritesService.shared)
        .environmentObject(WeatherViewModel())
        .environmentObject(SettingsViewModel())
}
