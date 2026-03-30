//
//  WeatherModels.swift
//  power-weather
//
//  Created by Лев Шилов on 30.03.2026.
//

import Foundation

struct CurrentWeatherResponse: Codable {
    let location: Location
    let current: CurrentWeather
}

struct ForecastResponse: Codable {
    let location: Location
    let current: CurrentWeather
    let forecast: Forecast
}

struct Location: Codable {
    let name: String
    let region: String
    let country: String
    let lat: Double
    let lon: Double
    let localtime: String
    let localtimeEpoch: Int

    enum CodingKeys: String, CodingKey {
        case name, region, country, lat, lon, localtime
        case localtimeEpoch = "localtime_epoch"
    }
}

struct CurrentWeather: Codable {
    let tempC: Double
    let isDay: Int
    let condition: WeatherCondition
    let windKph: Double
    let humidity: Int
    let feelslikeC: Double
    let uv: Double

    enum CodingKeys: String, CodingKey {
        case tempC = "temp_c"
        case isDay = "is_day"
        case condition
        case windKph = "wind_kph"
        case humidity
        case feelslikeC = "feelslike_c"
        case uv
    }
}

struct WeatherCondition: Codable {
    let text: String
    let icon: String
    let code: Int
}

struct Forecast: Codable {
    let forecastday: [ForecastDay]
}

struct ForecastDay: Codable {
    let date: String
    let day: DayWeather
    let hour: [HourWeather]
}

struct DayWeather: Codable {
    let maxtempC: Double
    let mintempC: Double
    let condition: WeatherCondition

    enum CodingKeys: String, CodingKey {
        case maxtempC = "maxtemp_c"
        case mintempC = "mintemp_c"
        case condition
    }
}

struct HourWeather: Codable {
    let time: String
    let timeEpoch: Int
    let tempC: Double
    let isDay: Int
    let condition: WeatherCondition

    enum CodingKeys: String, CodingKey {
        case time
        case timeEpoch = "time_epoch"
        case tempC = "temp_c"
        case isDay = "is_day"
        case condition
    }
}
