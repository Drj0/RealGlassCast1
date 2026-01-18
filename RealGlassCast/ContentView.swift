//
//  ContentView.swift
//  RealGlassCast
//
//  Created by Dheeraj on 18/01/26.
//test checksss//

import SwiftUI
import CoreLocation

struct ContentView: View {
    @EnvironmentObject var weatherViewModel: WeatherViewModel
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var favoritesService: FavoritesService
    @EnvironmentObject var settingsViewModel: SettingsViewModel
    @StateObject private var locationService = LocationService.shared
    @State private var showSearchView = false
    @State private var showSettingsView = false
    @State private var showProfileView = false
    @State private var showFavoritesView = false
    @State private var hasRequestedInitialLocation = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background Gradient
                LinearGradient(
                    colors: [
                        Color.blue.opacity(0.3),
                        Color.purple.opacity(0.2),
                        Color.pink.opacity(0.2)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header with Search and Profile Buttons
                        HStack {
                            Text("Weather")
                                .font(.system(size: 32, weight: .bold))
                            Spacer()
                            
                            // Search Button
                            Button(action: {
                                HapticManager.shared.impact(style: .light)
                                showSearchView = true
                            }) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.primary)
                                    .frame(width: 44, height: 44)
                                    .glassEffect(cornerRadius: 22)
                            }
                            
                            // Favorites Button
                            Button(action: {
                                HapticManager.shared.impact(style: .light)
                                showFavoritesView = true
                            }) {
                                ZStack(alignment: .topTrailing) {
                                    Image(systemName: "heart.fill")
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(.red)
                                        .frame(width: 44, height: 44)
                                        .glassEffect(cornerRadius: 22)
                                    
                                    // Badge showing count
                                    if !favoritesService.favorites.isEmpty {
                                        Text("\(favoritesService.favorites.count)")
                                            .font(.caption2)
                                            .fontWeight(.bold)
                                            .foregroundColor(.white)
                                            .frame(width: 18, height: 18)
                                            .background(Color.blue)
                                            .clipShape(Circle())
                                            .offset(x: 4, y: -4)
                                    }
                                }
                            }
                            
                            // Settings Button
                            Button(action: {
                                HapticManager.shared.impact(style: .light)
                                showSettingsView = true
                            }) {
                                Image(systemName: "gearshape.fill")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.primary)
                                    .frame(width: 44, height: 44)
                                    .glassEffect(cornerRadius: 22)
                            }
                            
                            // Profile Button
                            Button(action: {
                                HapticManager.shared.impact(style: .light)
                                showProfileView = true
                            }) {
                                Image(systemName: "person.circle.fill")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.primary)
                                    .frame(width: 44, height: 44)
                                    .glassEffect(cornerRadius: 22)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top)
                        
                        // Weather Content
                        if weatherViewModel.isLoading {
                            Spacer()
                            ProgressView()
                                .scaleEffect(1.5)
                                .padding()
                            Spacer()
                        } else if let error = weatherViewModel.error {
                            VStack(spacing: 16) {
                                Image(systemName: "exclamationmark.triangle")
                                    .font(.system(size: 48))
                                    .foregroundColor(.orange)
                                Text("Error")
                                    .font(.headline)
                                Text(error.localizedDescription)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal)
                                
                                Button("Try Again") {
                                    Task {
                                        if weatherViewModel.location != nil {
                                            await weatherViewModel.refresh()
                                        }
                                    }
                                }
                                .buttonStyle(.borderedProminent)
                            }
                            .padding()
                        } else if let weather = weatherViewModel.currentWeather {
                            // Current Weather Card
                            GlassEffectContainer(cornerRadius: 30) {
                                VStack(spacing: 20) {
                                    // Location with Favorite Button
                                    HStack {
                                        Spacer()
                                        
                                        Text(weatherViewModel.displayCityName)
                                            .font(.system(size: 28, weight: .bold))
                                        
                                        // Favorite Button
                                        Button(action: {
                                            HapticManager.shared.notification(type: .success)
                                            FavoritesService.shared.toggleFavorite(
                                                name: weatherViewModel.displayCityName,
                                                country: weather.sys.country,
                                                latitude: weather.coord.lat,
                                                longitude: weather.coord.lon
                                            )
                                        }) {
                                            Image(systemName: FavoritesService.shared.isFavorite(
                                                name: weatherViewModel.displayCityName,
                                                country: weather.sys.country
                                            ) ? "heart.fill" : "heart")
                                                .font(.title2)
                                                .foregroundColor(FavoritesService.shared.isFavorite(
                                                    name: weatherViewModel.displayCityName,
                                                    country: weather.sys.country
                                                ) ? .red : .secondary)
                                        }
                                        
                                        Spacer()
                                    }
                                    
                                    // Temperature
                                    Text(settingsViewModel.format(weather.main.temp))
                                        .font(.system(size: 72, weight: .thin))
                                    
                                    // Weather Description
                                    if let weatherCondition = weather.weather.first {
                                        Text(weatherCondition.description.capitalized)
                                            .font(.title3)
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    // Additional Info
                                    HStack(spacing: 30) {
                                        InfoItem(
                                            icon: "thermometer",
                                            label: "Feels like",
                                            value: settingsViewModel.format(weather.main.feelsLike)
                                        )
                                        InfoItem(
                                            icon: "humidity",
                                            label: "Humidity",
                                            value: "\(weather.main.humidity)%"
                                        )
                                        InfoItem(
                                            icon: "wind",
                                            label: "Wind",
                                            value: settingsViewModel.formatWindSpeed(weather.wind.speed)
                                        )
                                    }
                                    .padding(.top)
                                }
                                .padding(.vertical, 8)
                            }
                            .padding(.horizontal)
                            
                            // Forecast Section
                            if let forecast = weatherViewModel.forecast {
                                VStack(alignment: .leading, spacing: 16) {
                                    Text("Hourly Forecast")
                                        .font(.headline)
                                        .padding(.horizontal)
                                    
                                    // Hourly Forecast ScrollView
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 12) {
                                            ForEach(forecast.list.prefix(12), id: \.dt) { item in
                                                ForecastCard(item: item)
                                            }
                                        }
                                        .padding(.horizontal)
                                    }
                                    
                                    // Daily Summary
                                    GlassEffectContainer(cornerRadius: 20) {
                                        VStack(spacing: 0) {
                                            ForEach(getDailyForecasts(from: forecast.list), id: \.date) { daily in
                                                DailyForecastRow(daily: daily)
                                                
                                                if daily.date != getDailyForecasts(from: forecast.list).last?.date {
                                                    Divider()
                                                        .padding(.horizontal)
                                                }
                                            }
                                        }
                                    }
                                    .padding(.horizontal)
                                }
                            }
                        } else {
                            // Empty State
                            Spacer()
                            VStack(spacing: 20) {
                                Image(systemName: "cloud.sun")
                                    .font(.system(size: 64))
                                    .foregroundColor(.secondary)
                                Text("No Weather Data")
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                Text("Search for a city to see weather information")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal)
                                
                                Button(action: {
                                    showSearchView = true
                                }) {
                                    HStack {
                                        Image(systemName: "magnifyingglass")
                                        Text("Search City")
                                    }
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 24)
                                    .padding(.vertical, 12)
                                    .background(Color.accentColor)
                                    .cornerRadius(12)
                                }
                            }
                            .padding()
                            Spacer()
                        }
                    }
                    .animation(.easeOut(duration: 0.3), value: weatherViewModel.currentWeather != nil)
                }
                .refreshable {
                    HapticManager.shared.impact(style: .medium)
                    await weatherViewModel.refresh()
                    HapticManager.shared.notification(type: .success)
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showSearchView) {
                CitySearchView(weatherViewModel: weatherViewModel)
            }
            .sheet(isPresented: $showSettingsView) {
                SettingsView()
            }
            .sheet(isPresented: $showProfileView) {
                ProfileView(authViewModel: authViewModel)
            }
            .sheet(isPresented: $showFavoritesView) {
                FavoritesView()
            }
            .onChange(of: locationService.authorizationStatus) { oldStatus, newStatus in
                // When permission is granted for the first time, fetch weather
                if oldStatus == .notDetermined &&
                   (newStatus == .authorizedWhenInUse || newStatus == .authorizedAlways) {
                    Task {
                        do {
                            let location = try await LocationService.shared.getCurrentLocation()
                            await weatherViewModel.fetchWeatherAndForecast(
                                latitude: location.coordinate.latitude,
                                longitude: location.coordinate.longitude
                            )
                        } catch {
                            print("❌ Failed to get location after permission granted: \(error)")
                        }
                    }
                }
            }
            .onAppear {
                // Request location on first appear if not determined yet
                if !hasRequestedInitialLocation {
                    hasRequestedInitialLocation = true
                    if locationService.authorizationStatus == .notDetermined {
                        locationService.requestPermission()
                    } else if locationService.authorizationStatus == .authorizedWhenInUse ||
                              locationService.authorizationStatus == .authorizedAlways {
                        // Already authorized, fetch weather
                        if weatherViewModel.currentWeather == nil {
                            Task {
                                do {
                                    let location = try await LocationService.shared.getCurrentLocation()
                                    await weatherViewModel.fetchWeatherAndForecast(
                                        latitude: location.coordinate.latitude,
                                        longitude: location.coordinate.longitude
                                    )
                                } catch {
                                    print("❌ Failed to get initial location: \(error)")
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Info Item View
struct InfoItem: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.secondary)
            Text(value)
                .font(.headline)
            Text(label)
                .font(.footnote)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - Forecast Card (Hourly)
struct ForecastCard: View {
    @EnvironmentObject var settingsViewModel: SettingsViewModel
    let item: ForecastItem
    
    var body: some View {
        VStack(spacing: 8) {
            // Time
            Text(formattedTime)
                .font(.footnote)
                .foregroundColor(.secondary)
            
            // Weather Icon
            Image(systemName: weatherIcon(for: item.weather.first?.icon ?? ""))
                .font(.title2)
                .symbolRenderingMode(.multicolor)
            
            // Temperature
            Text(settingsViewModel.format(item.main.temp))
                .font(.headline)
        }
        .frame(width: 60, height: 100)
        .background(.ultraThinMaterial)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(0.2), lineWidth: 1)
        )
    }
    
    private var formattedTime: String {
        let date = Date(timeIntervalSince1970: item.dt)
        let formatter = DateFormatter()
        formatter.dateFormat = "h a"  // Locale-aware: "3 PM" style
        formatter.amSymbol = "AM"
        formatter.pmSymbol = "PM"
        return formatter.string(from: date)
    }
}

// MARK: - Daily Forecast Row
struct DailyForecastRow: View {
    @EnvironmentObject var settingsViewModel: SettingsViewModel
    let daily: DailyForecast
    
    var body: some View {
        HStack {
            // Day name
            Text(daily.dayName)
                .font(.subheadline)
                .frame(width: 80, alignment: .leading)
            
            Spacer()
            
            // Weather icon
            Image(systemName: weatherIcon(for: daily.icon))
                .font(.title3)
                .symbolRenderingMode(.multicolor)
                .frame(width: 40)
            
            Spacer()
            
            // Rain probability if significant
            if daily.pop > 0.1 {
                HStack(spacing: 2) {
                    Image(systemName: "drop.fill")
                        .font(.caption2)
                        .foregroundColor(.blue)
                    Text("\(Int(daily.pop * 100))%")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
                .frame(width: 50)
            } else {
                Spacer()
                    .frame(width: 50)
            }
            
            // Temp range
            HStack(spacing: 8) {
                Text(settingsViewModel.format(daily.tempMin))
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .frame(width: 50, alignment: .trailing)
                
                Text(settingsViewModel.format(daily.tempMax))
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .frame(width: 50, alignment: .trailing)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

// MARK: - Daily Forecast Model
struct DailyForecast: Identifiable {
    let id = UUID()
    let date: Date
    let dayName: String
    let icon: String
    let tempMin: Double
    let tempMax: Double
    let pop: Double
}

// MARK: - Helper Functions

/// Maps OpenWeatherMap icon codes to SF Symbols
func weatherIcon(for code: String) -> String {
    switch code {
    case "01d": return "sun.max.fill"
    case "01n": return "moon.fill"
    case "02d": return "cloud.sun.fill"
    case "02n": return "cloud.moon.fill"
    case "03d", "03n": return "cloud.fill"
    case "04d", "04n": return "smoke.fill"
    case "09d", "09n": return "cloud.drizzle.fill"
    case "10d": return "cloud.sun.rain.fill"
    case "10n": return "cloud.moon.rain.fill"
    case "11d", "11n": return "cloud.bolt.rain.fill"
    case "13d", "13n": return "snowflake"
    case "50d", "50n": return "cloud.fog.fill"
    default: return "cloud.fill"
    }
}

/// Groups forecast items by day and returns daily summaries
func getDailyForecasts(from items: [ForecastItem]) -> [DailyForecast] {
    let calendar = Calendar.current
    var dailyData: [Date: (items: [ForecastItem], icon: String)] = [:]
    
    for item in items {
        let date = Date(timeIntervalSince1970: item.dt)
        let startOfDay = calendar.startOfDay(for: date)
        
        if dailyData[startOfDay] == nil {
            dailyData[startOfDay] = (items: [], icon: item.weather.first?.icon ?? "")
        }
        dailyData[startOfDay]?.items.append(item)
    }
    
    let formatter = DateFormatter()
    formatter.dateFormat = "EEE"
    
    let today = calendar.startOfDay(for: Date())
    
    return dailyData.keys.sorted().prefix(5).map { date in
        let data = dailyData[date]!
        let temps = data.items.map { $0.main.temp }
        let pops = data.items.map { $0.pop }
        
        let dayName: String
        if calendar.isDate(date, inSameDayAs: today) {
            dayName = "Today"
        } else {
            dayName = formatter.string(from: date)
        }
        
        return DailyForecast(
            date: date,
            dayName: dayName,
            icon: data.icon,
            tempMin: temps.min() ?? 0,
            tempMax: temps.max() ?? 0,
            pop: pops.max() ?? 0
        )
    }
}

#Preview {
    ContentView()
        .environmentObject(WeatherViewModel.previewMock())
        .environmentObject(AuthViewModel.previewUnauthenticated())
        .environmentObject(FavoritesService.shared)
        .environmentObject(SettingsViewModel())
}
