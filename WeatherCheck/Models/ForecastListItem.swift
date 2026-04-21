import Foundation

struct ForecastListItem: Identifiable, Equatable, Hashable {
    let id: UUID
    var date: Date
    var temperatureCelsius: Double
    var conditionDescription: String
    var iconCode: String
}
