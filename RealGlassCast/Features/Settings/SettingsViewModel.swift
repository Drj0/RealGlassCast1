//
//  SettingsViewModel.swift
//  RealGlassCast
//
//  Created by Dheeraj on 18/01/26.
//

import SwiftUI
import Combine

// MARK: - Temperature Unit

enum TemperatureUnit: String, CaseIterable, Identifiable {
    case celsius = "C"
    case fahrenheit = "F"
    
    var id: String { self.rawValue }
    
    var symbol: String {
        return "°\(self.rawValue)"
    }
}

// MARK: - Speed Unit

enum SpeedUnit: String, CaseIterable, Identifiable {
    case kmh = "kmh"
    case mph = "mph"
    
    var id: String { self.rawValue }
    
    var displayName: String {
        switch self {
        case .kmh: return "km/h"
        case .mph: return "mph"
        }
    }
}

// MARK: - Appearance Mode

enum AppearanceMode: String, CaseIterable, Identifiable {
    case system = "system"
    case light = "light"
    case dark = "dark"
    
    var id: String { self.rawValue }
    
    var displayName: String {
        switch self {
        case .system: return "System"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }
    
    var icon: String {
        switch self {
        case .system: return "circle.lefthalf.filled"
        case .light: return "sun.max.fill"
        case .dark: return "moon.fill"
        }
    }
    
    /// Returns the `ColorScheme` to apply, or `nil` for system default.
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

// MARK: - Settings View Model

class SettingsViewModel: ObservableObject {
    // Temperature
    @AppStorage("temperatureUnit") var temperatureUnitStr: String = TemperatureUnit.celsius.rawValue
    
    // Speed
    @AppStorage("speedUnit") var speedUnitStr: String = SpeedUnit.kmh.rawValue
    
    // Appearance
    @AppStorage("appearanceMode") var appearanceModeStr: String = AppearanceMode.system.rawValue
    
    var temperatureUnit: TemperatureUnit {
        get {
            TemperatureUnit(rawValue: temperatureUnitStr) ?? .celsius
        }
        set {
            temperatureUnitStr = newValue.rawValue
            objectWillChange.send()
        }
    }
    
    var speedUnit: SpeedUnit {
        get {
            SpeedUnit(rawValue: speedUnitStr) ?? .kmh
        }
        set {
            speedUnitStr = newValue.rawValue
            objectWillChange.send()
        }
    }
    
    var appearanceMode: AppearanceMode {
        get {
            AppearanceMode(rawValue: appearanceModeStr) ?? .system
        }
        set {
            appearanceModeStr = newValue.rawValue
            objectWillChange.send()
        }
    }
    
    /// The `ColorScheme` to apply at the root level.
    /// Returns `nil` for system default (respects OS setting).
    var preferredColorScheme: ColorScheme? {
        appearanceMode.colorScheme
    }
    
    // Helper to convert temperature
    func convert(_ tempCelsius: Double) -> Double {
        switch temperatureUnit {
        case .celsius:
            return tempCelsius
        case .fahrenheit:
            return (tempCelsius * 9/5) + 32
        }
    }
    
    // Helper to format temperature string
    func format(_ tempCelsius: Double) -> String {
        let converted = convert(tempCelsius)
        return "\(Int(round(converted)))\(temperatureUnit.symbol)" // e.g. "25°C" or "77°F"
    }
    
    // Helper to format wind speed (m/s from API)
    func formatWindSpeed(_ metersPerSecond: Double) -> String {
        switch speedUnit {
        case .kmh:
            // Convert m/s to km/h (1 m/s = 3.6 km/h)
            let kmh = metersPerSecond * 3.6
            return "\(Int(round(kmh))) km/h"
        case .mph:
            // Convert m/s to mph (1 m/s = 2.237 mph)
            let mph = metersPerSecond * 2.237
            return "\(Int(round(mph))) mph"
        }
    }
}

