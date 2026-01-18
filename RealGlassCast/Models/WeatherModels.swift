//
//  WeatherModels.swift
//  RealGlassCast
//
//  Created by Dheeraj on 18/01/26.
//

import Foundation

// MARK: - Current Weather Response
struct CurrentWeatherResponse: Codable, @unchecked Sendable {
    let coord: Coordinate
    let weather: [Weather]
    let base: String
    let main: MainWeather
    let visibility: Int?
    let wind: Wind
    let clouds: Clouds
    let dt: TimeInterval
    let sys: System
    let timezone: Int?
    let id: Int?
    let name: String
    let cod: Int?
}

// MARK: - Weather Forecast Response
struct WeatherForecastResponse: Codable, @unchecked Sendable {
    let cod: String
    let message: Int
    let cnt: Int
    let list: [ForecastItem]
    let city: City
}

// MARK: - Coordinate
struct Coordinate: Codable {
    let lon: Double
    let lat: Double
}

// MARK: - Weather Condition
struct Weather: Codable {
    let id: Int
    let main: String
    let description: String
    let icon: String
}

// MARK: - Main Weather Data
struct MainWeather: Codable {
    let temp: Double
    let feelsLike: Double
    let tempMin: Double
    let tempMax: Double
    let pressure: Int
    let humidity: Int
    let seaLevel: Int?
    let grndLevel: Int?
    let tempKf: Double?
    
    enum CodingKeys: String, CodingKey {
        case temp
        case feelsLike = "feels_like"
        case tempMin = "temp_min"
        case tempMax = "temp_max"
        case pressure
        case humidity
        case seaLevel = "sea_level"
        case grndLevel = "grnd_level"
        case tempKf = "temp_kf"
    }
}

// MARK: - Wind
struct Wind: Codable {
    let speed: Double
    let deg: Int?
    let gust: Double?
}

// MARK: - Clouds
struct Clouds: Codable {
    let all: Int
}

// MARK: - System
struct System: Codable {
    let type: Int?
    let id: Int?
    let country: String
    let sunrise: TimeInterval
    let sunset: TimeInterval
}

// MARK: - Forecast Item
struct ForecastItem: Codable {
    let dt: TimeInterval
    let main: MainWeather
    let weather: [Weather]
    let clouds: Clouds
    let wind: Wind
    let visibility: Int?
    let pop: Double
    let rain: Rain?
    let snow: Snow?
    let sys: ForecastSystem
    let dtTxt: String
    
    enum CodingKeys: String, CodingKey {
        case dt
        case main
        case weather
        case clouds
        case wind
        case visibility
        case pop
        case rain
        case snow
        case sys
        case dtTxt = "dt_txt"
    }
}

// MARK: - Rain
struct Rain: Codable {
    let threeHour: Double?
    
    enum CodingKeys: String, CodingKey {
        case threeHour = "3h"
    }
}

// MARK: - Snow
struct Snow: Codable {
    let threeHour: Double?
    
    enum CodingKeys: String, CodingKey {
        case threeHour = "3h"
    }
}

// MARK: - Forecast System
struct ForecastSystem: Codable {
    let pod: String
}

// MARK: - City
struct City: Codable {
    let id: Int
    let name: String
    let coord: Coordinate
    let country: String
    let population: Int
    let timezone: Int
    let sunrise: TimeInterval
    let sunset: TimeInterval
}
