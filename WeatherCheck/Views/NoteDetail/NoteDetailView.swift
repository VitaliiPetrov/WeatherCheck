import SwiftUI

struct NoteDetailView: View {
    @State private var viewModel: NoteDetailViewModel

    init(note: WeatherNote, weatherService: WeatherServicing) {
        _viewModel = State(
            initialValue: NoteDetailViewModel(note: note, weatherService: weatherService)
        )
    }

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text(viewModel.note.text)
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(.primary)
                    Text(NoteDateFormatters.detailString(from: viewModel.note.createdAt))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            Section("At the time of the note") {
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(viewModel.note.locationName)
                            .font(.headline)
                        Text(viewModel.note.conditionDescription.capitalized)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    WeatherIconImage(iconCode: viewModel.note.iconCode, size: 56)
                }
                .padding(.vertical, 4)

                LabeledContent("Temperature") {
                    Text("\(detailTemperature(viewModel.note.temperatureCelsius))°")
                        .monospacedDigit()
                }
            }

            Section {
                if viewModel.isLoadingForecast {
                    HStack {
                        Spacer()
                        ProgressView()
                        Spacer()
                    }
                    .listRowBackground(Color.clear)
                } else if let message = viewModel.forecastError {
                    Text(message)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } else if viewModel.forecastItems.isEmpty {
                    Text("No daily forecast rows returned.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(viewModel.forecastItems) { item in
                        ForecastRowView(item: item)
                    }
                }
            } header: {
                Text("Next 7 days — \(viewModel.note.locationName)")
            } footer: {
                Text("Each row is that day’s forecast at the clock time in \(viewModel.note.locationName) that matches when you saved this note (nearest hour in the data).")
                    .font(.footnote)
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Details")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadForecastIfNeeded()
        }
    }

    private func detailTemperature(_ value: Double) -> String {
        let rounded = (value * 10).rounded() / 10
        if rounded.truncatingRemainder(dividingBy: 1) == 0 {
            return String(Int(rounded))
        }
        return String(format: "%.1f", rounded)
    }
}
