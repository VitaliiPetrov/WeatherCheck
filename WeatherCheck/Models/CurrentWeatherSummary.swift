import Foundation

struct CurrentWeatherSummary: Equatable {
    var locationName: String
    var temperatureCelsius: Double
    var conditionDescription: String
    var iconCode: String
}
