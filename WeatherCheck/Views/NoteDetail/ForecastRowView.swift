import SwiftUI

struct ForecastRowView: View {
    let item: ForecastListItem

    var body: some View {
        HStack(spacing: 12) {
            Text(NoteDateFormatters.forecastString(from: item.date))
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("\(temperatureString)°")
                .font(.body.monospacedDigit())
                .frame(minWidth: 44, alignment: .trailing)
            WeatherIconImage(iconCode: item.iconCode, size: 32)
        }
        .padding(.vertical, 4)
    }

    private var temperatureString: String {
        let rounded = (item.temperatureCelsius * 10).rounded() / 10
        if rounded.truncatingRemainder(dividingBy: 1) == 0 {
            return String(Int(rounded))
        }
        return String(format: "%.1f", rounded)
    }
}
