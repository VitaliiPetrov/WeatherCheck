import SwiftUI

struct WeatherIconImage: View {
    let iconCode: String
    var size: CGFloat = 40

    var body: some View {
        Group {
            if let wmo = WMOWeatherStyle.wmoCode(fromIconCode: iconCode) {
                Image(systemName: WMOWeatherStyle.symbolName(for: wmo))
                    .font(.system(size: size * 0.62))
                    .symbolRenderingMode(.multicolor)
                    .frame(width: size, height: size)
            } else if let url = legacyOpenWeatherIconURL(iconCode) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFit()
                    case .failure:
                        Image(systemName: "cloud.sun")
                            .symbolRenderingMode(.multicolor)
                    case .empty:
                        ProgressView()
                    @unknown default:
                        Image(systemName: "cloud")
                    }
                }
                .frame(width: size, height: size)
            } else {
                Image(systemName: "cloud.fill")
                    .font(.system(size: size * 0.55))
                    .foregroundStyle(.secondary)
                    .frame(width: size, height: size)
            }
        }
        .accessibilityHidden(true)
    }

    private func legacyOpenWeatherIconURL(_ code: String) -> URL? {
        let trimmed = code.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !trimmed.hasPrefix("wmo:") else { return nil }
        return URL(string: "https://openweathermap.org/img/wn/\(trimmed)@2x.png")
    }
}
