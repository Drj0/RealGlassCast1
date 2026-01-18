//
//  CitySearchView.swift
//  RealGlassCast
//
//  Created by Dheeraj on 18/01/26.
//

import SwiftUI
import CoreLocation

struct CitySearchView: View {
    @StateObject private var searchViewModel = CitySearchViewModel()
    @ObservedObject var weatherViewModel: WeatherViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @FocusState private var isSearchFieldFocused: Bool
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                backgroundGradient
                
                VStack(spacing: 20) {
                    // Search Bar
                    searchBar
                    
                    if searchViewModel.isSearching {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle())
                            .scaleEffect(1.2)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else if !searchViewModel.searchResults.isEmpty {
                        resultsList
                    } else if !searchViewModel.searchText.isEmpty {
                        emptySearchState
                    } else {
                        // Current Location Row (Initial State)
                        Button(action: {
                            HapticManager.shared.impact(style: .medium)
                            Task {
                                do {
                                    let location = try await LocationService.shared.getCurrentLocation()
                                    await weatherViewModel.fetchWeatherAndForecast(
                                        latitude: location.coordinate.latitude,
                                        longitude: location.coordinate.longitude
                                    )
                                    dismiss()
                                } catch {
                                    print("Location error: \(error)")
                                }
                            }
                        }) {
                            HStack(spacing: 16) {
                                // Icon Container
                                ZStack {
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                colors: [.blue.opacity(0.6), .cyan.opacity(0.6)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .frame(width: 50, height: 50)
                                    
                                    Image(systemName: "location.fill")
                                        .font(.title3)
                                        .foregroundColor(.white)
                                }
                                .glassEffect(cornerRadius: 25, opacity: 0.1)
                                
                                // Info
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Current Location")
                                        .font(.title3)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.primary)
                                    
                                    Text("GPS Location")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .tracking(1)
                                }
                                
                                Spacer()
                                
                               Image(systemName: "location.circle")
                                    .font(.title2)
                                    .foregroundColor(.accentColor)
                            }
                            .padding(16)
                            .glassEffect(cornerRadius: 20, opacity: 0.2)
                            .padding(.horizontal)
                        }
                        .padding(.top, 8)
                        
                        Spacer()
                    }
                }
                .padding(.top)
            }
            .navigationTitle("Search City")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        HapticManager.shared.impact(style: .light)
                        dismiss()
                    }
                    .foregroundColor(.accentColor)
                }
            }
            .onAppear {
                isSearchFieldFocused = true
            }
        }
    }
    
    // MARK: - Background
    
    private var backgroundGradient: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
            
            LinearGradient(
                colors: colorScheme == .dark
                    ? [Color.purple.opacity(0.15), Color.blue.opacity(0.1)]
                    : [Color.blue.opacity(0.08), Color.purple.opacity(0.05)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ).ignoresSafeArea()
        }
    }
    
    // MARK: - Search Bar
    
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("Search for a city...", text: $searchViewModel.searchText)
                .focused($isSearchFieldFocused)
                .foregroundColor(.primary)
                .textInputAutocapitalization(.words)
                .tint(.accentColor)
                .onSubmit {
                    searchViewModel.searchCities()
                }
                .onChange(of: searchViewModel.searchText) { oldValue, newValue in
                    if !newValue.isEmpty {
                        Task {
                            try? await Task.sleep(nanoseconds: 500_000_000)
                            if searchViewModel.searchText == newValue {
                                searchViewModel.searchCities()
                            }
                        }
                    } else {
                        searchViewModel.searchResults = []
                    }
                }
            
            if !searchViewModel.searchText.isEmpty {
                Button(action: {
                    HapticManager.shared.impact(style: .light)
                    searchViewModel.clearSearch()
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(Color.primary.opacity(0.1), lineWidth: 1)
        )
        .padding(.horizontal)
    }
    
    // MARK: - Results List
    
    private var resultsList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(searchViewModel.searchResults) { result in
                    Button(action: {
                        HapticManager.shared.impact(style: .medium)
                        Task {
                            await weatherViewModel.fetchWeatherAndForecast(
                                latitude: result.latitude,
                                longitude: result.longitude
                            )
                            dismiss()
                        }
                    }) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(result.name)
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                Text(result.displayName)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary.opacity(0.6))
                                .font(.caption)
                        }
                        .padding(16)
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(Color.primary.opacity(0.05), lineWidth: 1)
                        )
                        .padding(.horizontal)
                    }
                }
            }
            .padding(.bottom)
        }
    }
    
    // MARK: - States
    
    private var initialState: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "globe.americas.fill")
                .font(.system(size: 64))
                .symbolRenderingMode(.hierarchical)
                .foregroundColor(.secondary.opacity(0.5))
            
            Text("Discover the World")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text("Enter a city name to explore weather\nconditions anywhere")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Spacer()
            Spacer()
        }
    }
    
    private var emptySearchState: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "magnifyingglass")
                .font(.system(size: 48))
                .foregroundColor(.secondary.opacity(0.5))
            
            Text("No Cities Found")
                .font(.headline)
                .foregroundColor(.primary)
            
            Text("Check the spelling or try a different search")
                .font(.subheadline)
                .foregroundColor(.secondary)
            Spacer()
            Spacer()
        }
    }
}

#Preview {
    CitySearchView(weatherViewModel: WeatherViewModel.previewMock())
}
