//
//  WeatherProvider.swift
//  GlasscastWidget
//
//  Timeline provider that fetches weather data from shared container.
//

import WidgetKit

/// Timeline provider for the weather widget
struct WeatherProvider: TimelineProvider {
    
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
