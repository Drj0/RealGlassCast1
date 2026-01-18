//
//  WeatherEntry.swift
//  GlasscastWidget
//
//  Timeline entry model for the weather widget.
//

import WidgetKit 
import Foundation

// MARK: - WeatherEntry

/// Timeline entry containing weather data for display
struct WeatherEntry: TimelineEntry {
    let date: Date
    let cityName: String
    let temperature: Double         // Celsius
    let temperatureHigh: Double     // Celsius
    let temperatureLow: Double      // Celsius
    let conditionDescription: String
    let conditionIcon: String       // SF Symbol name
    let humidity: Int
    let isPlaceholder: Bool
    
    /// Creates entry from shared weather data
    static func from(_ data: SharedWeatherData) -> WeatherEntry {
        WeatherEntry(
            date: data.timestamp,
            cityName: data.cityName,
            temperature: data.temperature,
            temperatureHigh: data.temperatureHigh,
            temperatureLow: data.temperatureLow,
            conditionDescription: data.conditionDescription,
            conditionIcon: mapWeatherIcon(data.conditionIcon),
            humidity: data.humidity,
            isPlaceholder: false
        )
    }
    
    /// Placeholder for widget preview
    static var placeholder: WeatherEntry {
        WeatherEntry(
            date: Date(),
            cityName: "San Francisco",
            temperature: 18,
            temperatureHigh: 22,
            temperatureLow: 14,
            conditionDescription: "Partly Cloudy",
            conditionIcon: "cloud.sun.fill",
            humidity: 65,
            isPlaceholder: true
        )
    }
    
    /// Maps OpenWeatherMap icon codes to SF Symbols
    private static func mapWeatherIcon(_ code: String) -> String {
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
}
