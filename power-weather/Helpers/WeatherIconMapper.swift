//
//  WeatherIconMapper.swift
//  power-weather
//
//  Created by Лев Шилов on 30.03.2026.
//

import UIKit

enum WeatherIconMapper {

    static func symbolName(for code: Int, isDay: Bool) -> String {
        switch code {
        case 1000:
            return isDay ? "sun.max.fill" : "moon.fill"
        case 1003:
            return isDay ? "cloud.sun.fill" : "cloud.moon.fill"
        case 1006:
            return "cloud.fill"
        case 1009:
            return "smoke.fill"
        case 1030, 1135, 1147:
            return "cloud.fog.fill"
        case 1063, 1150, 1153, 1180, 1183:
            return "cloud.drizzle.fill"
        case 1066, 1210, 1213, 1216, 1219, 1222, 1225, 1255, 1258:
            return "cloud.snow.fill"
        case 1069, 1072, 1168, 1171, 1198, 1201, 1204, 1207, 1237, 1249, 1252:
            return "cloud.sleet.fill"
        case 1087, 1273, 1276:
            return "cloud.bolt.rain.fill"
        case 1114, 1117:
            return "wind.snow"
        case 1186, 1189, 1192, 1195, 1240, 1243, 1246:
            return "cloud.rain.fill"
        case 1261, 1264:
            return "cloud.hail.fill"
        case 1279, 1282:
            return "cloud.snow.fill"
        default:
            return "cloud.fill"
        }
    }
}
