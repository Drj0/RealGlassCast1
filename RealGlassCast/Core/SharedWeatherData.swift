//
//  SharedWeatherData.swift
//  RealGlassCast
//
//  Created by Dheeraj on 19/01/26.
//
//  Shared data model for passing weather between main app and widget.
//  Uses App Groups for cross-target data sharing.
//

import Foundation

/// App Group identifier for shared container
let appGroupIdentifier = "group.com.glasscast.shared"

/// Codable model for sharing weather data between app and widget
struct SharedWeatherData: Codable {
    let cityName: String
    let temperature: Double          // Celsius
    let temperatureHigh: Double      // Celsius
    let temperatureLow: Double       // Celsius
    let conditionDescription: String
    let conditionIcon: String        // OpenWeatherMap icon code
    let humidity: Int
    let windSpeed: Double            // m/s
    let timestamp: Date
    
    /// Saves weather data to shared App Group container
    static func save(_ data: SharedWeatherData) {
        guard let defaults = UserDefaults(suiteName: appGroupIdentifier) else {
            print("❌ [SharedWeatherData] Failed to access App Group container")
            return
        }
        
        do {
            let encoded = try JSONEncoder().encode(data)
            defaults.set(encoded, forKey: "currentWeather")
            defaults.synchronize()
            print("✅ [SharedWeatherData] Saved weather for widget: \(data.cityName)")
        } catch {
            print("❌ [SharedWeatherData] Failed to encode: \(error)")
        }
    }
    
    /// Loads weather data from shared App Group container
    static func load() -> SharedWeatherData? {
        guard let defaults = UserDefaults(suiteName: appGroupIdentifier),
              let data = defaults.data(forKey: "currentWeather") else {
            print("ℹ️ [SharedWeatherData] No cached weather data found")
            return nil
        }
        
        do {
            return try JSONDecoder().decode(SharedWeatherData.self, from: data)
        } catch {
            print("❌ [SharedWeatherData] Failed to decode: \(error)")
            return nil
        }
    }
    
    /// Placeholder data for widget preview
    static var placeholder: SharedWeatherData {
        SharedWeatherData(
            cityName: "San Francisco",
            temperature: 18,
            temperatureHigh: 22,
            temperatureLow: 14,
            conditionDescription: "Partly Cloudy",
            conditionIcon: "02d",
            humidity: 65,
            windSpeed: 5.2,
            timestamp: Date()
        )
    }
}
