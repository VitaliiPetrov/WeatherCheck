import SwiftUI

struct NoteRowView: View {
    let note: WeatherNote

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(note.text)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                Text(NoteDateFormatters.listString(from: note.createdAt))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 4) {
                Text(temperatureString)
                    .font(.title3.monospacedDigit())
                    .foregroundStyle(.primary)
                WeatherIconImage(iconCode: note.iconCode, size: 36)
            }
        }
        .padding(.vertical, 4)
    }

    private var temperatureString: String {
        let value = note.temperatureCelsius
        let rounded = (value * 10).rounded() / 10
        return "\(rounded)°"
    }
}
