import Foundation

struct WeatherNote: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    var text: String
    var createdAt: Date
    var locationName: String
    var temperatureCelsius: Double
    var conditionDescription: String
    var iconCode: String
}
