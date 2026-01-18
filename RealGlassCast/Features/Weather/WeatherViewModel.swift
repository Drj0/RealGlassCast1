//
//  WeatherViewModel.swift
//  RealGlassCast
//
//  Created by Dheeraj on 18/01/26.
//

import Foundation
import SwiftUI
import Combine
import CoreLocation

@MainActor
class WeatherViewModel: ObservableObject {
    @Published var currentWeather: CurrentWeatherResponse?
    @Published var forecast: WeatherForecastResponse?
    @Published var isLoading: Bool = false
    @Published var error: WeatherError?
    @Published var location: (latitude: Double, longitude: Double)?
    @Published var locationPermissionDenied: Bool = false
    @Published var overriddenCityName: String?  // Proper city name from reverse geocoding
    
    private let weatherService: WeatherServiceProtocol
    private let locationService = LocationService.shared
    
    /// Returns the proper city name to display (reverse geocoded name or API name)
    var displayCityName: String {
        overriddenCityName ?? currentWeather?.name ?? "Unknown"
    }
    
    // MARK: - Initialization
    
    init(service: WeatherServiceProtocol = WeatherService.shared, skipAutoFetch: Bool = false) {
        self.weatherService = service
        // Automatically fetch weather for current location on init
        if !skipAutoFetch {
            Task {
                await fetchWeatherForCurrentLocation()
            }
        }
    }
    
    // MARK: - Fetch Weather for Current Location
    
    /// Fetches weather based on user's current location
    func fetchWeatherForCurrentLocation() async {
        isLoading = true
        error = nil
        
        do {
            let userLocation = try await locationService.getCurrentLocation()
            let latitude = userLocation.coordinate.latitude
            let longitude = userLocation.coordinate.longitude
            
            // Get proper city name via reverse geocoding
            if let cityName = await locationService.getCityName(latitude: latitude, longitude: longitude) {
                overriddenCityName = cityName
            }
            
            await fetchWeatherAndForecast(latitude: latitude, longitude: longitude)
        } catch is LocationError {
            // Location permission denied or not available - just don't show default city
            locationPermissionDenied = true
            isLoading = false
        } catch {
            // Other errors - just don't show default city
            isLoading = false
        }
    }
    
    // MARK: - Fetch Weather
    func fetchWeather(latitude: Double, longitude: Double) async {
        isLoading = true
        error = nil
        location = (latitude: latitude, longitude: longitude)
        
        do {
            let current = try await weatherService.fetchCurrentWeather(latitude: latitude, longitude: longitude)
            currentWeather = current
        } catch let weatherError as WeatherError {
            self.error = weatherError
            currentWeather = nil
        } catch _ {
            self.error = WeatherError.unknownError
            currentWeather = nil
        }
        
        isLoading = false
    }
    
    // MARK: - Fetch Forecast
    func fetchForecast(latitude: Double, longitude: Double) async {
        isLoading = true
        error = nil
        location = (latitude: latitude, longitude: longitude)
        
        do {
            let forecastData = try await weatherService.fetchForecast(latitude: latitude, longitude: longitude)
            forecast = forecastData
        } catch let weatherError as WeatherError {
            self.error = weatherError
            forecast = nil
        } catch _ {
            self.error = WeatherError.unknownError
            forecast = nil
        }
        
        isLoading = false
    }
    
    // MARK: - Fetch Both
    func fetchWeatherAndForecast(latitude: Double, longitude: Double) async {
        isLoading = true
        defer { isLoading = false }
        error = nil
        location = (latitude: latitude, longitude: longitude)
        
        // Also get proper city name via reverse geocoding
        async let cityNameTask = locationService.getCityName(latitude: latitude, longitude: longitude)
        async let currentTask = weatherService.fetchCurrentWeather(latitude: latitude, longitude: longitude)
        async let forecastTask = weatherService.fetchForecast(latitude: latitude, longitude: longitude)
        
        // Get city name first
        if let cityName = await cityNameTask {
            overriddenCityName = cityName
        } else {
            overriddenCityName = nil  // Let it fall back to API name
        }
        
        do {
            let (current, forecastData) = try await (currentTask, forecastTask)
            currentWeather = current
            forecast = forecastData
            error = nil
            
            // Save weather data for widget
            saveWeatherForWidget(current: current, forecast: forecastData)
        } catch is CancellationError {
            // Ignore cancellation errors
            return
        } catch let weatherError as WeatherError {
            // Check for wrapped cancellation error
            if case .networkError(let inner) = weatherError {
                if let urlError = inner as? URLError, urlError.code == .cancelled {
                    return
                }
                if inner is CancellationError {
                    return
                }
            }
            
            self.error = weatherError
            // Don't clear existing data if one request fails
            if currentWeather == nil && forecast == nil {
                currentWeather = nil
                forecast = nil
            }
        } catch {
            // Check for general cancellation
            if let urlError = error as? URLError, urlError.code == .cancelled {
                return
            }
            
            self.error = WeatherError.unknownError
            if currentWeather == nil && forecast == nil {
                currentWeather = nil
                forecast = nil
            }
        }
    }
    
    // MARK: - Widget Data Sharing
    
    /// Saves current weather data to App Group for widget access
    private func saveWeatherForWidget(current: CurrentWeatherResponse, forecast: WeatherForecastResponse?) {
        // Calculate high/low from forecast or use current temp
        var tempHigh = current.main.tempMax
        var tempLow = current.main.tempMin
        
        if let forecastList = forecast?.list, !forecastList.isEmpty {
            // Get today's forecast items for better high/low
            let calendar = Calendar.current
            let today = calendar.startOfDay(for: Date())
            let todayItems = forecastList.filter {
                calendar.isDate(Date(timeIntervalSince1970: $0.dt), inSameDayAs: today)
            }
            
            if !todayItems.isEmpty {
                let todayTemps = todayItems.map { $0.main.temp }
                tempHigh = todayTemps.max() ?? current.main.tempMax
                tempLow = todayTemps.min() ?? current.main.tempMin
            }
        }
        
        let sharedData = SharedWeatherData(
            cityName: displayCityName,
            temperature: current.main.temp,
            temperatureHigh: tempHigh,
            temperatureLow: tempLow,
            conditionDescription: current.weather.first?.description.capitalized ?? "Unknown",
            conditionIcon: current.weather.first?.icon ?? "01d",
            humidity: current.main.humidity,
            windSpeed: current.wind.speed,
            timestamp: Date()
        )
        
        SharedWeatherData.save(sharedData)
    }
    
    // MARK: - Refresh
    // MARK: - Refresh
    func refresh() async {
        if let location = location {
            await fetchWeatherAndForecast(latitude: location.latitude, longitude: location.longitude)
        } else {
            // If no location data (e.g. empty state), try fetching current location again
            await fetchWeatherForCurrentLocation()
        }
    }
}

// MARK: - Preview Helpers
extension WeatherViewModel {
    /// Creates a mock ViewModel for previews
    @MainActor
    static func previewMock() -> WeatherViewModel {
        let viewModel = WeatherViewModel(skipAutoFetch: true)
        
        // Mock current weather
        viewModel.currentWeather = CurrentWeatherResponse(
            coord: Coordinate(lon: -122.4194, lat: 37.7749),
            weather: [
                Weather(
                    id: 800,
                    main: "Clear",
                    description: "clear sky",
                    icon: "01d"
                )
            ],
            base: "stations",
            main: MainWeather(
                temp: 20.5,
                feelsLike: 19.8,
                tempMin: 18.0,
                tempMax: 22.0,
                pressure: 1013,
                humidity: 65,
                seaLevel: nil,
                grndLevel: nil,
                tempKf: nil
            ),
            visibility: 10000,
            wind: Wind(speed: 3.2, deg: 270, gust: nil),
            clouds: Clouds(all: 0),
            dt: Date().timeIntervalSince1970,
            sys: System(
                type: 1,
                id: 5122,
                country: "US",
                sunrise: Date().timeIntervalSince1970,
                sunset: Date().timeIntervalSince1970 + 36000
            ),
            timezone: -28800,
            id: 5391959,
            name: "San Francisco",
            cod: 200
        )
        
        // Mock forecast - simplified to avoid type-checking issues
        let baseTime = Date().timeIntervalSince1970
        let baseTemp = 18.0
        let baseMain = MainWeather(
            temp: baseTemp,
            feelsLike: baseTemp - 1.0,
            tempMin: baseTemp - 2.0,
            tempMax: baseTemp + 2.0,
            pressure: 1013,
            humidity: 60,
            seaLevel: nil,
            grndLevel: nil,
            tempKf: 0.5
        )
        let baseWeather = Weather(id: 800, main: "Clear", description: "clear sky", icon: "01d")
        
        var mockForecastItems: [ForecastItem] = []
        for index in 0..<5 {
            let item = ForecastItem(
                dt: baseTime + Double(index * 3600 * 3),
                main: baseMain,
                weather: [baseWeather],
                clouds: Clouds(all: 0),
                wind: Wind(speed: 2.5, deg: 270, gust: nil),
                visibility: 10000,
                pop: 0.0,
                rain: nil,
                snow: nil,
                sys: ForecastSystem(pod: "d"),
                dtTxt: "2024-01-18 12:00:00"
            )
            mockForecastItems.append(item)
        }
        
        let mockCity = City(
            id: 5391959,
            name: "San Francisco",
            coord: Coordinate(lon: -122.4194, lat: 37.7749),
            country: "US",
            population: 873965,
            timezone: -28800,
            sunrise: baseTime,
            sunset: baseTime + 36000
        )
        
        viewModel.forecast = WeatherForecastResponse(
            cod: "200",
            message: 0,
            cnt: 5,
            list: mockForecastItems,
            city: mockCity
        )
        
        viewModel.location = (latitude: 37.7749, longitude: -122.4194)
        
        return viewModel
    }
}

// MARK: - Preview
#Preview {
    struct WeatherPreviewView: View {
        @StateObject private var viewModel = WeatherViewModel.previewMock()
        
        var body: some View {
            VStack(spacing: 20) {
                if let weather = viewModel.currentWeather {
                    Text(weather.name)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text(weather.weather.first?.description.capitalized ?? "")
                        .font(.title2)
                    
                    Text("\(Int(weather.main.temp))°C")
                        .font(.system(size: 72, weight: .thin))
                    
                    HStack(spacing: 30) {
                        VStack {
                            Text("Feels like")
                                .font(.caption)
                            Text("\(Int(weather.main.feelsLike))°C")
                                .fontWeight(.semibold)
                        }
                        VStack {
                            Text("Humidity")
                                .font(.caption)
                            Text("\(weather.main.humidity)%")
                                .fontWeight(.semibold)
                        }
                        VStack {
                            Text("Wind")
                                .font(.caption)
                            Text("\(Int(weather.wind.speed)) m/s")
                                .fontWeight(.semibold)
                        }
                    }
                }
                
                if let forecast = viewModel.forecast {
                    Text("Forecast: \(forecast.list.count) items")
                        .font(.headline)
                }
                
                if let error = viewModel.error {
                    Text("Error: \(error.localizedDescription)")
                        .foregroundColor(.red)
                        .padding()
                }
            }
            .padding()
        }
    }
    
    return WeatherPreviewView()
}
