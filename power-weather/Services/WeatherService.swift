//
//  WeatherService.swift
//  power-weather
//
//  Created by Лев Шилов on 30.03.2026.
//

import Foundation

enum WeatherError: LocalizedError {
    case invalidURL
    case invalidResponse

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid request URL"
        case .invalidResponse: return "Invalid server response"
        }
    }
}

final class WeatherService {

    private let apiKey = "fa8b3df74d4042b9aa7135114252304"
    private let baseURL = "https://api.weatherapi.com/v1"

    func fetchCurrent(lat: Double, lon: Double) async throws -> CurrentWeatherResponse {
        let urlString = "\(baseURL)/current.json?key=\(apiKey)&q=\(lat),\(lon)&lang=ru"
        guard let url = URL(string: urlString) else {
            throw WeatherError.invalidURL
        }
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw WeatherError.invalidResponse
        }
        return try JSONDecoder().decode(CurrentWeatherResponse.self, from: data)
    }

    func fetchForecast(lat: Double, lon: Double) async throws -> ForecastResponse {
        let urlString = "\(baseURL)/forecast.json?key=\(apiKey)&q=\(lat),\(lon)&days=3&lang=ru"
        guard let url = URL(string: urlString) else {
            throw WeatherError.invalidURL
        }
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw WeatherError.invalidResponse
        }
        return try JSONDecoder().decode(ForecastResponse.self, from: data)
    }
}
