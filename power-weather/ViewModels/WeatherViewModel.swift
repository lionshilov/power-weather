//
//  WeatherViewModel.swift
//  power-weather
//
//  Created by Лев Шилов on 30.03.2026.
//

import Foundation
import CoreLocation

// MARK: - State

enum WeatherState {
    case loading
    case loaded
    case error(String)
}

// MARK: - Display Models

struct HourlyDisplayItem {
    let time: String
    let temperature: String
    let iconName: String
}

struct DailyDisplayItem {
    let dayName: String
    let highTemp: Int
    let lowTemp: Int
    let iconName: String
}

// MARK: - ViewModel

final class WeatherViewModel {

    var onStateChanged: ((WeatherState) -> Void)?

    private(set) var cityName = ""
    private(set) var currentTemp = ""
    private(set) var conditionText = ""
    private(set) var highLowText = ""
    private(set) var feelsLike = ""
    private(set) var humidity = ""
    private(set) var windSpeed = ""
    private(set) var uvIndex = ""
    private(set) var isDay = true
    private(set) var hourlyItems: [HourlyDisplayItem] = []
    private(set) var dailyItems: [DailyDisplayItem] = []

    private let locationService = LocationService()
    private let weatherService = WeatherService()
    private let moscow = CLLocationCoordinate2D(latitude: 55.7558, longitude: 37.6173)

    init() {
        locationService.delegate = self
    }

    func loadWeather() {
        onStateChanged?(.loading)
        locationService.requestLocation()
    }

    // MARK: - Networking

    private func fetchWeather(for coordinate: CLLocationCoordinate2D) {
        Task {
            do {
                async let currentData = weatherService.fetchCurrent(
                    lat: coordinate.latitude,
                    lon: coordinate.longitude
                )
                async let forecastData = weatherService.fetchForecast(
                    lat: coordinate.latitude,
                    lon: coordinate.longitude
                )
                let (currentResponse, forecastResponse) = try await (currentData, forecastData)
                processResponse(current: currentResponse, forecast: forecastResponse)
                onStateChanged?(.loaded)
            } catch {
                onStateChanged?(.error("Не удалось загрузить данные о погоде.\nПроверьте подключение к интернету."))
            }
        }
    }

    // MARK: - Data Processing

    private func processResponse(current: CurrentWeatherResponse, forecast: ForecastResponse) {
        let weather = current.current
        cityName = current.location.name
        currentTemp = "\(Int(weather.tempC.rounded()))°"
        conditionText = weather.condition.text
        isDay = weather.isDay == 1

        if let today = forecast.forecast.forecastday.first {
            highLowText = "Макс.: \(Int(today.day.maxtempC.rounded()))°  Мин.: \(Int(today.day.mintempC.rounded()))°"
        }

        feelsLike = "\(Int(weather.feelslikeC.rounded()))°"
        humidity = "\(weather.humidity)%"
        windSpeed = "\(Int(weather.windKph.rounded())) км/ч"
        uvIndex = "\(Int(weather.uv))"

        let localtimeEpoch = forecast.location.localtimeEpoch
        buildHourlyItems(from: forecast.forecast.forecastday, localtimeEpoch: localtimeEpoch)
        buildDailyItems(from: forecast.forecast.forecastday)
    }

    private func buildHourlyItems(from days: [ForecastDay], localtimeEpoch: Int) {
        var items: [HourlyDisplayItem] = []
        var isFirstMatch = true

        let allHours = Array(days.prefix(2)).flatMap { $0.hour }
        for hour in allHours {
            // Пропускаем часы, которые уже полностью в прошлом (более часа назад)
            guard hour.timeEpoch + 3600 > localtimeEpoch else { continue }

            let localHourLabel: String
            if isFirstMatch {
                localHourLabel = "Сейчас"
                isFirstMatch = false
            } else {
                // Извлекаем час из строки времени "yyyy-MM-dd HH:mm"
                let components = hour.time.split(separator: " ")
                if components.count == 2 {
                    let timePart = components[1]
                    let hourPart = timePart.split(separator: ":").first.map(String.init) ?? "0"
                    localHourLabel = "\(hourPart):00"
                } else {
                    localHourLabel = hour.time
                }
            }

            items.append(HourlyDisplayItem(
                time: localHourLabel,
                temperature: "\(Int(hour.tempC.rounded()))°",
                iconName: WeatherIconMapper.symbolName(for: hour.condition.code, isDay: hour.isDay == 1)
            ))
        }

        hourlyItems = items
    }

    private func buildDailyItems(from days: [ForecastDay]) {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let dayNameFormatter = DateFormatter()
        dayNameFormatter.locale = Locale(identifier: "ru_RU")
        dayNameFormatter.dateFormat = "EEEE"

        dailyItems = days.enumerated().map { index, day in
            let name: String
            if index == 0 {
                name = "Сегодня"
            } else if let date = dateFormatter.date(from: day.date) {
                name = dayNameFormatter.string(from: date).capitalized
            } else {
                name = day.date
            }
            return DailyDisplayItem(
                dayName: name,
                highTemp: Int(day.day.maxtempC.rounded()),
                lowTemp: Int(day.day.mintempC.rounded()),
                iconName: WeatherIconMapper.symbolName(for: day.day.condition.code, isDay: true)
            )
        }
    }

    private func formatHour(_ hour: Int) -> String {
        return String(format: "%d:00", hour)
    }
}

// MARK: - LocationServiceDelegate

extension WeatherViewModel: LocationServiceDelegate {

    func locationService(_ service: LocationService, didUpdateCoordinate coordinate: CLLocationCoordinate2D) {
        fetchWeather(for: coordinate)
    }

    func locationServiceDidFail(_ service: LocationService) {
        fetchWeather(for: moscow)
    }
}
