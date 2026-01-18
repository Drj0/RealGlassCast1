//
//  GlasscastWidget.swift
//  GlasscastWidget
//
//  Weather widget using StaticConfiguration (no user configuration needed).
//

import WidgetKit
import SwiftUI

/// Timeline provider for the weather widget
struct WeatherTimelineProvider: TimelineProvider {
    
    typealias Entry = WeatherEntry
    
    /// Provides placeholder for widget gallery
    func placeholder(in context: Context) -> WeatherEntry {
        .placeholder
    }
    
    /// Provides snapshot for widget preview
    func getSnapshot(in context: Context, completion: @escaping (WeatherEntry) -> Void) {
        if context.isPreview {
            completion(.placeholder)
        } else {
            let entry = loadCurrentEntry()
            completion(entry)
        }
    }
    
    /// Provides timeline with refresh policy
    func getTimeline(in context: Context, completion: @escaping (Timeline<WeatherEntry>) -> Void) {
        let entry = loadCurrentEntry()
        
        // Refresh every 30 minutes
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: Date())!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        
        completion(timeline)
    }
    
    /// Loads weather entry from shared App Group container
    private func loadCurrentEntry() -> WeatherEntry {
        if let data = SharedWeatherData.load() {
            return WeatherEntry.from(data)
        }
        return .placeholder
    }
}

/// Main weather widget definition
struct GlasscastWidget: Widget {
    let kind: String = "GlasscastWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WeatherTimelineProvider()) { entry in
            GlasscastWidgetEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Glasscast Weather")
        .description("Current weather at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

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
