//
//  WeatherService.swift
//  RealGlassCast
//
//  Created by Dheeraj on 18/01/26.
//

import Foundation

// MARK: - Weather Service Protocol
protocol WeatherServiceProtocol: Sendable {
    func fetchCurrentWeather(latitude: Double, longitude: Double) async throws -> CurrentWeatherResponse
    func fetchForecast(latitude: Double, longitude: Double) async throws -> WeatherForecastResponse
}

actor WeatherService: WeatherServiceProtocol {
    static let shared = WeatherService()
    
    private let baseURL = "https://api.openweathermap.org/data/2.5"
    private let session = URLSession.shared
    
    // Nonisolated property to access API key without actor isolation issues
    nonisolated private static var apiKey: String {
        Secrets.openweathermapApiKey
    }
    
    private init() {}
    
    // MARK: - Fetch Current Weather
    func fetchCurrentWeather(latitude: Double, longitude: Double) async throws -> CurrentWeatherResponse {
        let apiKey = Self.apiKey
        let urlString = "\(baseURL)/weather?lat=\(latitude)&lon=\(longitude)&appid=\(apiKey)&units=metric"
        
        guard let url = URL(string: urlString) else {
            throw WeatherError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.cachePolicy = .reloadIgnoringLocalCacheData
        
        do {
            let (data, response) = try await session.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw WeatherError.invalidResponse
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
                throw WeatherError.apiError(httpResponse.statusCode, errorMessage)
            }
            
            let decoder = JSONDecoder()
            let weatherResponse = try decoder.decode(CurrentWeatherResponse.self, from: data)
            return weatherResponse
            
        } catch let error as WeatherError {
            throw error
        } catch let error as DecodingError {
            throw WeatherError.decodingError(error)
        } catch {
            throw WeatherError.networkError(error)
        }
    }
    
    // MARK: - Fetch 5 Day Forecast
    func fetchForecast(latitude: Double, longitude: Double) async throws -> WeatherForecastResponse {
        let apiKey = Self.apiKey
        let urlString = "\(baseURL)/forecast?lat=\(latitude)&lon=\(longitude)&appid=\(apiKey)&units=metric"
        
        guard let url = URL(string: urlString) else {
            throw WeatherError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.cachePolicy = .reloadIgnoringLocalCacheData
        
        do {
            let (data, response) = try await session.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw WeatherError.invalidResponse
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
                throw WeatherError.apiError(httpResponse.statusCode, errorMessage)
            }
            
            let decoder = JSONDecoder()
            let forecastResponse = try decoder.decode(WeatherForecastResponse.self, from: data)
            return forecastResponse
            
        } catch let error as WeatherError {
            throw error
        } catch let error as DecodingError {
            throw WeatherError.decodingError(error)
        } catch {
            throw WeatherError.networkError(error)
        }
    }
}
