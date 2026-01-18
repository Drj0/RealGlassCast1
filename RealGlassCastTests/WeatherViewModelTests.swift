//
//  WeatherViewModelTests.swift
//  RealGlassCastTests
//
//  Created by Dheeraj on 19/01/26.
//

import XCTest
@testable import RealGlassCast

// MARK: - Mock Service
actor MockWeatherService: WeatherServiceProtocol {
    
    var shouldFail: Bool = false
    var mockCurrentWeather: CurrentWeatherResponse?
    var mockForecast: WeatherForecastResponse?
    
    func fetchCurrentWeather(latitude: Double, longitude: Double) async throws -> CurrentWeatherResponse {
        if shouldFail {
            throw WeatherError.apiError(500, "Mock Server Error")
        }
        guard let weather = mockCurrentWeather else {
            throw WeatherError.invalidResponse
        }
        return weather
    }
    
    func fetchForecast(latitude: Double, longitude: Double) async throws -> WeatherForecastResponse {
        if shouldFail {
            throw WeatherError.apiError(500, "Mock Server Error")
        }
        guard let forecast = mockForecast else {
            throw WeatherError.invalidResponse
        }
        return forecast
    }
}

// MARK: - Test Suite
@MainActor
final class WeatherViewModelTests: XCTestCase {
    
    var viewModel: WeatherViewModel!
    var mockService: MockWeatherService!
    
    override func setUp() async throws {
        mockService = MockWeatherService()
        // inject mock service, skip auto fetch to keep tests clean
        viewModel = WeatherViewModel(service: mockService, skipAutoFetch: true)
    }
    
    override func tearDown() async throws {
        viewModel = nil
        mockService = nil
    }
    
    // MARK: - Helpers
    
    private func createMockCurrentWeather() -> CurrentWeatherResponse {
        CurrentWeatherResponse(
            coord: Coordinate(lon: -122.4194, lat: 37.7749),
            weather: [Weather(id: 800, main: "Clear", description: "clear sky", icon: "01d")],
            base: "stations",
            main: MainWeather(temp: 20.0, feelsLike: 19.0, tempMin: 18.0, tempMax: 22.0, pressure: 1013, humidity: 50, seaLevel: nil, grndLevel: nil, tempKf: nil),
            visibility: 10000,
            wind: Wind(speed: 5.0, deg: 180, gust: nil),
            clouds: Clouds(all: 0),
            dt: Date().timeIntervalSince1970,
            sys: System(type: 1, id: 1, country: "US", sunrise: 0, sunset: 0),
            timezone: -25200,
            id: 5391959,
            name: "San Francisco",
            cod: 200
        )
    }
    
    private func createMockForecast() -> WeatherForecastResponse {
        WeatherForecastResponse(
            cod: "200",
            message: 0,
            cnt: 1,
            list: [],
            city: City(id: 1, name: "San Francisco", coord: Coordinate(lon: 0, lat: 0), country: "US", population: 0, timezone: 0, sunrise: 0, sunset: 0)
        )
    }
    
    // MARK: - Tests
    
    /// Test 1: Successful Weather Fetch (Happy Path)
    func testFetchWeatherSuccess() async throws {
        // Given
        let expectedWeather = createMockCurrentWeather()
        await mockService.setMockCurrentWeather(expectedWeather)
        
        // When
        await viewModel.fetchWeather(latitude: 37.7749, longitude: -122.4194)
        
        // Then
        XCTAssertFalse(viewModel.isLoading, "Loading should be false after fetch")
        XCTAssertNil(viewModel.error, "Error should be nil on success")
        XCTAssertNotNil(viewModel.currentWeather, "Current weather should be populated")
        XCTAssertEqual(viewModel.currentWeather?.name, "San Francisco")
        XCTAssertEqual(viewModel.currentWeather?.main.temp, 20.0)
    }
    
    /// Test 2: API Error Handling (Unhappy Path)
    func testFetchWeatherFailure() async throws {
        // Given
        await mockService.setShouldFail(true)
        
        // When
        await viewModel.fetchWeather(latitude: 37.7749, longitude: -122.4194)
        
        // Then
        XCTAssertFalse(viewModel.isLoading, "Loading should be false after failure")
        XCTAssertNil(viewModel.currentWeather, "Current weather should be nil on failure")
        XCTAssertNotNil(viewModel.error, "Error should not be nil")
        
        if case .apiError(let code, _) = viewModel.error {
            XCTAssertEqual(code, 500)
        } else {
            XCTFail("Expected apiError but got \(String(describing: viewModel.error))")
        }
    }
    
    /// Test 3: Loading State Lifecycle
    func testLoadingStateLifecycle() async throws {
        // Given
        let expectedWeather = createMockCurrentWeather()
        await mockService.setMockCurrentWeather(expectedWeather)
        
        // Pre-check
        XCTAssertFalse(viewModel.isLoading)
        
        // When (we can't easily check 'during' without async hooks, but we verify it resets)
        await viewModel.fetchWeather(latitude: 37.7749, longitude: -122.4194)
        
        // Then
        XCTAssertFalse(viewModel.isLoading, "Loading should reset to false")
    }
    
    /// Test 4: Data Consistency
    func testFetchWeatherAndForecastConsistency() async throws {
        // Given
        let weather = createMockCurrentWeather()
        let forecast = createMockForecast()
        await mockService.setMockCurrentWeather(weather)
        await mockService.setMockForecast(forecast)
        
        // When
        await viewModel.fetchWeatherAndForecast(latitude: 37.7749, longitude: -122.4194)
        
        // Then
        XCTAssertNotNil(viewModel.currentWeather)
        XCTAssertNotNil(viewModel.forecast)
        XCTAssertNil(viewModel.error)
        XCTAssertEqual(viewModel.currentWeather?.name, "San Francisco")
    }
}

// Helper extension to set actor properties safely
extension MockWeatherService {
    func setShouldFail(_ fail: Bool) {
        self.shouldFail = fail
    }
    func setMockCurrentWeather(_ weather: CurrentWeatherResponse) {
        self.mockCurrentWeather = weather
    }
    func setMockForecast(_ forecast: WeatherForecastResponse) {
        self.mockForecast = forecast
    }
}
