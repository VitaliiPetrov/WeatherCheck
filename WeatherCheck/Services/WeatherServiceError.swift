import Foundation

enum WeatherServiceError: LocalizedError {
    case invalidURL
    case noNetwork(Error)
    case invalidResponse(statusCode: Int)
    case decodingFailed
    case emptyCity
    case locationNotFound

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Could not build a valid weather request URL."
        case .noNetwork:
            return "No network connection. Check Wi‑Fi or cellular data and try again."
        case .invalidResponse(let code):
            return "Weather service returned an error (code \(code))."
        case .decodingFailed:
            return "Could not read the weather response."
        case .emptyCity:
            return "City name cannot be empty."
        case .locationNotFound:
            return "That place could not be found. Try a nearby city name."
        }
    }
}
