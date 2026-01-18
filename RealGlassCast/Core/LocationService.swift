//
//  LocationService.swift
//  RealGlassCast
//
//  Created by Dheeraj on 18/01/26.
//

import Foundation
import CoreLocation
import Combine

/// Service for managing user location
@MainActor
final class LocationService: NSObject, ObservableObject {
    
    /// Shared singleton instance
    static let shared = LocationService()
    
    // MARK: - Published Properties
    
    @Published private(set) var currentLocation: CLLocation?
    @Published private(set) var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var error: Error?
    
    // MARK: - Private Properties
    
    private let locationManager = CLLocationManager()
    private var locationContinuation: CheckedContinuation<CLLocation, Error>?
    
    // MARK: - Initialization
    
    private override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyKilometer
        authorizationStatus = locationManager.authorizationStatus
    }
    
    // MARK: - Public Methods
    
    /// Requests location permission from the user
    func requestPermission() {
        locationManager.requestWhenInUseAuthorization()
    }
    
    /// Gets the current location (one-time)
    /// - Returns: The user's current location
    /// - Throws: Error if location cannot be obtained
    func getCurrentLocation() async throws -> CLLocation {
        isLoading = true
        error = nil
        
        defer { isLoading = false }
        
        // Check authorization
        switch authorizationStatus {
        case .notDetermined:
            requestPermission()
            // Wait a moment for user to respond
            try await Task.sleep(nanoseconds: 500_000_000)
            if authorizationStatus == .notDetermined {
                throw LocationError.permissionNotDetermined
            }
            return try await getCurrentLocation()
            
        case .denied, .restricted:
            throw LocationError.permissionDenied
            
        case .authorizedWhenInUse, .authorizedAlways:
            break
            
        @unknown default:
            throw LocationError.unknown
        }
        
        // Get location
        return try await withCheckedThrowingContinuation { continuation in
            self.locationContinuation = continuation
            locationManager.requestLocation()
        }
    }
    
    /// Checks if location permission has been granted
    var hasLocationPermission: Bool {
        authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways
    }
    
    // MARK: - Reverse Geocoding
    
    /// Gets the city name from coordinates using Apple's geocoder
    /// - Parameters:
    ///   - latitude: Latitude coordinate
    ///   - longitude: Longitude coordinate
    /// - Returns: City name or nil if not found
    func getCityName(latitude: Double, longitude: Double) async -> String? {
        let geocoder = CLGeocoder()
        let location = CLLocation(latitude: latitude, longitude: longitude)
        
        do {
            let placemarks = try await geocoder.reverseGeocodeLocation(location)
            if let placemark = placemarks.first {
                // Try locality first (city), then subAdministrativeArea, then administrativeArea
                return placemark.locality 
                    ?? placemark.subAdministrativeArea 
                    ?? placemark.administrativeArea
            }
        } catch {
            print("❌ Reverse geocoding failed: \(error)")
        }
        
        return nil
    }
}

// MARK: - CLLocationManagerDelegate

extension LocationService: CLLocationManagerDelegate {
    
    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        
        Task { @MainActor in
            self.currentLocation = location
            self.locationContinuation?.resume(returning: location)
            self.locationContinuation = nil
        }
    }
    
    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in
            self.error = error
            self.locationContinuation?.resume(throwing: error)
            self.locationContinuation = nil
        }
    }
    
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            self.authorizationStatus = manager.authorizationStatus
        }
    }
}

// MARK: - Location Error

enum LocationError: LocalizedError {
    case permissionNotDetermined
    case permissionDenied
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .permissionNotDetermined:
            return "Location permission not determined"
        case .permissionDenied:
            return "Location permission denied"
        case .unknown:
            return "Unknown location error"
        }
    }
}
