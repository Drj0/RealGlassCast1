//
//  SettingsView.swift
//  RealGlassCast
//
//  Created by Dheeraj on 18/01/26.
//

import SwiftUI
import CoreLocation

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var settingsViewModel: SettingsViewModel
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var locationService = LocationService.shared
    
    @State private var smartAlerts = true
    
    var body: some View {
        ZStack {
            // Adaptive Background
            Color(.systemBackground)
                .ignoresSafeArea()
            
            // Subtle gradient overlay
            LinearGradient(
                colors: colorScheme == .dark
                    ? [Color.purple.opacity(0.15), Color.blue.opacity(0.1)]
                    : [Color.blue.opacity(0.05), Color.purple.opacity(0.03)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button(action: {
                        HapticManager.shared.impact(style: .light)
                        dismiss()
                    }) {
                        Image(systemName: "chevron.left")
                            .font(.title2)
                            .foregroundColor(.primary)
                            .padding(10)
                            .background(Color(.secondarySystemBackground))
                            .clipShape(Circle())
                    }
                    
                    Spacer()
                    
                    Text("Settings")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    // Invisible spacer for balance
                    Color.clear.frame(width: 44, height: 44)
                }
                .padding()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        
                        // Units & Standards
                        VStack(alignment: .leading, spacing: 12) {
                            sectionHeader("UNITS & STANDARDS")
                            
                            // Temperature Toggle
                            GlassEffectContainer {
                                HStack {
                                    Image(systemName: "thermometer")
                                        .foregroundColor(.secondary)
                                    
                                    Text("Temperature")
                                        .foregroundColor(.primary)
                                        .fontWeight(.semibold)
                                    
                                    Spacer()
                                    
                                    // Custom Segmented Control Style
                                    HStack(spacing: 0) {
                                        Button(action: {
                                            HapticManager.shared.selection()
                                            withAnimation {
                                                settingsViewModel.temperatureUnit = .celsius
                                            }
                                        }) {
                                            Text("°C")
                                                .font(.caption)
                                                .fontWeight(.bold)
                                                .frame(width: 36, height: 28)
                                                .background(settingsViewModel.temperatureUnit == .celsius ? Color.accentColor.opacity(0.3) : Color.clear)
                                                .foregroundColor(settingsViewModel.temperatureUnit == .celsius ? .primary : .secondary)
                                                .cornerRadius(14)
                                        }
                                        
                                        Button(action: {
                                            HapticManager.shared.selection()
                                            withAnimation {
                                                settingsViewModel.temperatureUnit = .fahrenheit
                                            }
                                        }) {
                                            Text("°F")
                                                .font(.caption)
                                                .fontWeight(.bold)
                                                .frame(width: 36, height: 28)
                                                .background(settingsViewModel.temperatureUnit == .fahrenheit ? Color.accentColor.opacity(0.3) : Color.clear)
                                                .foregroundColor(settingsViewModel.temperatureUnit == .fahrenheit ? .primary : .secondary)
                                                .cornerRadius(14)
                                        }
                                    }
                                    .padding(2)
                                    .background(Color(.tertiarySystemBackground))
                                    .clipShape(Capsule())
                                }
                            }
                            
                            // Wind Speed Toggle
                            GlassEffectContainer {
                                HStack {
                                    Image(systemName: "wind")
                                        .foregroundColor(.secondary)
                                    
                                    Text("Wind Speed")
                                        .foregroundColor(.primary)
                                        .fontWeight(.semibold)
                                    
                                    Spacer()
                                    
                                    // Custom Segmented Control Style
                                    HStack(spacing: 0) {
                                        Button(action: {
                                            HapticManager.shared.selection()
                                            withAnimation {
                                                settingsViewModel.speedUnit = .kmh
                                            }
                                        }) {
                                            Text("km/h")
                                                .font(.caption)
                                                .fontWeight(.bold)
                                                .frame(width: 44, height: 28)
                                                .background(settingsViewModel.speedUnit == .kmh ? Color.accentColor.opacity(0.3) : Color.clear)
                                                .foregroundColor(settingsViewModel.speedUnit == .kmh ? .primary : .secondary)
                                                .cornerRadius(14)
                                        }
                                        
                                        Button(action: {
                                            HapticManager.shared.selection()
                                            withAnimation {
                                                settingsViewModel.speedUnit = .mph
                                            }
                                        }) {
                                            Text("mph")
                                                .font(.caption)
                                                .fontWeight(.bold)
                                                .frame(width: 44, height: 28)
                                                .background(settingsViewModel.speedUnit == .mph ? Color.accentColor.opacity(0.3) : Color.clear)
                                                .foregroundColor(settingsViewModel.speedUnit == .mph ? .primary : .secondary)
                                                .cornerRadius(14)
                                        }
                                    }
                                    .padding(2)
                                    .background(Color(.tertiarySystemBackground))
                                    .clipShape(Capsule())
                                }
                            }
                        }
                        
                        // Appearance
                        VStack(alignment: .leading, spacing: 12) {
                            sectionHeader("APPEARANCE")
                            
                            GlassEffectContainer {
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack {
                                        Image(systemName: settingsViewModel.appearanceMode.icon)
                                            .foregroundColor(.secondary)
                                        Text("Theme")
                                            .foregroundColor(.primary)
                                            .fontWeight(.semibold)
                                        Spacer()
                                    }
                                    
                                    // Segmented Picker
                                    HStack(spacing: 0) {
                                        ForEach(AppearanceMode.allCases) { mode in
                                            Button(action: {
                                                HapticManager.shared.selection()
                                                withAnimation(.easeInOut(duration: 0.2)) {
                                                    settingsViewModel.appearanceMode = mode
                                                }
                                            }) {
                                                HStack(spacing: 6) {
                                                    Image(systemName: mode.icon)
                                                        .font(.caption)
                                                    Text(mode.displayName)
                                                        .font(.caption)
                                                        .fontWeight(.medium)
                                                }
                                                .frame(maxWidth: .infinity)
                                                .padding(.vertical, 10)
                                                .background(
                                                    settingsViewModel.appearanceMode == mode
                                                        ? Color.accentColor.opacity(0.2)
                                                        : Color.clear
                                                )
                                                .foregroundColor(
                                                    settingsViewModel.appearanceMode == mode
                                                        ? .primary
                                                        : .secondary
                                                )
                                            }
                                        }
                                    }
                                    .background(Color(.tertiarySystemBackground))
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                }
                            }
                        }
                        
                        // Personalization
                        VStack(alignment: .leading, spacing: 12) {
                            sectionHeader("PERSONALIZATION")
                            
                            GlassEffectContainer {
                                Toggle(isOn: $smartAlerts) {
                                    HStack {
                                        Image(systemName: "bell.fill")
                                            .foregroundColor(.secondary)
                                        Text("Smart Alerts")
                                            .foregroundColor(.primary)
                                            .fontWeight(.semibold)
                                    }
                                }
                                .tint(.accentColor)
                                .onChange(of: smartAlerts) { _ in
                                    HapticManager.shared.selection()
                                }
                            }
                            
                            GlassEffectContainer {
                                Button(action: {
                                    HapticManager.shared.impact(style: .light)
                                    // Open iOS Settings for this app
                                    if let url = URL(string: UIApplication.openSettingsURLString) {
                                        UIApplication.shared.open(url)
                                    }
                                }) {
                                    HStack {
                                        Image(systemName: "location.fill")
                                            .foregroundColor(.secondary)
                                        Text("Location Access")
                                            .foregroundColor(.primary)
                                        Spacer()
                                        Text(locationStatusText)
                                            .foregroundColor(.accentColor)
                                            .font(.caption)
                                            .fontWeight(.bold)
                                        Image(systemName: "chevron.right")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        
                        Spacer().frame(height: 20)
                        
                        // Sign In / Sign Out Button
                        Button(action: {
                            if authViewModel.isGuest {
                                HapticManager.shared.impact(style: .medium)
                                withAnimation {
                                    authViewModel.exitGuestMode()
                                }
                                dismiss()
                            } else {
                                HapticManager.shared.notification(type: .warning)
                                Task {
                                    await authViewModel.signOut()
                                    dismiss()
                                }
                            }
                        }) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 30)
                                    .fill(authViewModel.isGuest ? Color.blue.opacity(0.1) : Color.red.opacity(0.1))
                                
                                RoundedRectangle(cornerRadius: 30)
                                    .stroke(authViewModel.isGuest ? Color.blue.opacity(0.3) : Color.red.opacity(0.3), lineWidth: 1)
                                
                                HStack {
                                    Image(systemName: authViewModel.isGuest ? "person.badge.key.fill" : "power")
                                    Text(authViewModel.isGuest ? "LOGIN / SIGN UP" : "SIGN OUT SESSION")
                                        .fontWeight(.bold)
                                        .tracking(1)
                                }
                                .foregroundColor(authViewModel.isGuest ? .blue : .red)
                                .padding()
                            }
                            .frame(height: 60)
                        }
                        
                        // Footer
                        VStack(spacing: 4) {
                            Text("Glasscast")
                                .font(.caption)
                                .foregroundColor(.secondary.opacity(0.5))
                                .tracking(2)
                            
                            HStack(spacing: 20) {
                                Text("PRIVACY")
                                Text("LEGAL")
                            }
                            .font(.caption2)
                            .foregroundColor(.secondary.opacity(0.4))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 20)
                        
                    }
                    .padding()
                }
            }
        }
    }
    
    // MARK: - Helpers
    
    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.caption)
            .fontWeight(.bold)
            .foregroundColor(.secondary)
            .tracking(1)
            .padding(.leading, 8)
    }
    
    // Computed property to get location permission status text
    private var locationStatusText: String {
        switch locationService.authorizationStatus {
        case .notDetermined:
            return "Not Set"
        case .restricted:
            return "Restricted"
        case .denied:
            return "Denied"
        case .authorizedWhenInUse:
            return "While Using"
        case .authorizedAlways:
            return "Always"
        @unknown default:
            return "Unknown"
        }
    }
}

// Hex Color Init Helper
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    SettingsView()
        .environmentObject(SettingsViewModel())
        .environmentObject(AuthViewModel.previewUnauthenticated())
}
