//
//  WidgetViews.swift
//  GlasscastWidget
//
//  SwiftUI views for small and medium widget sizes.
//

import SwiftUI
import WidgetKit

// MARK: - Small Widget View

struct SmallWidgetView: View {
    let entry: WeatherEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Weather Icon
            HStack {
                Image(systemName: entry.conditionIcon)
                    .font(.system(size: 28))
                    .symbolRenderingMode(.multicolor)
                Spacer()
            }
            
            Spacer()
            
            // Temperature
            Text(formatTemperature(entry.temperature))
                .font(.system(size: 36, weight: .semibold, design: .rounded))
                .foregroundStyle(.primary)
            
            // City Name
            Text(entry.cityName)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .padding()
        .containerBackground(for: .widget) {
            Color(.systemBackground)
        }
    }
    
    private func formatTemperature(_ celsius: Double) -> String {
        "\(Int(round(celsius)))°"
    }
}

// MARK: - Medium Widget View

struct MediumWidgetView: View {
    let entry: WeatherEntry
    
    var body: some View {
        HStack(spacing: 16) {
            // Left: Main weather info
            VStack(alignment: .leading, spacing: 4) {
                // City
                Text(entry.cityName)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                
                // Temperature
                Text(formatTemperature(entry.temperature))
                    .font(.system(size: 48, weight: .thin, design: .rounded))
                    .foregroundStyle(.primary)
                
                // Condition
                Text(entry.conditionDescription)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            // Right: Icon and details
            VStack(alignment: .trailing, spacing: 12) {
                // Weather Icon
                Image(systemName: entry.conditionIcon)
                    .font(.system(size: 40))
                    .symbolRenderingMode(.multicolor)
                
                Spacer()
                
                // High/Low
                HStack(spacing: 8) {
                    Label("H: \(formatTemperature(entry.temperatureHigh))", systemImage: "arrow.up")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    Label("L: \(formatTemperature(entry.temperatureLow))", systemImage: "arrow.down")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .labelStyle(.titleOnly)
            }
        }
        .padding()
        .containerBackground(for: .widget) {
            Color(.systemBackground)
        }
    }
    
    private func formatTemperature(_ celsius: Double) -> String {
        "\(Int(round(celsius)))°"
    }
}

// MARK: - Widget Entry View

struct GlasscastWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: WeatherEntry
    
    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        default:
            SmallWidgetView(entry: entry)
        }
    }
}

// MARK: - Previews

#Preview("Small", as: .systemSmall) {
    GlasscastWidget()
} timeline: {
    WeatherEntry.placeholder
}

#Preview("Medium", as: .systemMedium) {
    GlasscastWidget()
} timeline: {
    WeatherEntry.placeholder
}
