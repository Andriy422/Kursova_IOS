import SwiftUI

struct RaceDetailView: View {
    @State private var vm: RaceDetailViewModel

    init(weekend: RaceWeekend) {
        _vm = State(initialValue: RaceDetailViewModel(weekend: weekend))
    }

    var body: some View {
        List {
            Section("Про гонку") { infoContent }
                .listRowBackground(Theme.card)

            Section("Погода на старті гонки") { weatherContent }
                .listRowBackground(Theme.card)

            Section("Результат") { resultContent }
                .listRowBackground(Theme.card)

            if let error = vm.errorMessage {
                Section { Text(error).foregroundStyle(.red) }
                    .listRowBackground(Theme.card)
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle(vm.weekend.meeting.meetingName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Theme.background, for: .navigationBar)
        .environment(\.locale, Locale(identifier: "uk_UA"))
        .task { await vm.load() }
    }

    // MARK: - Інформація

    @ViewBuilder
    private var infoContent: some View {
        LabeledContent("Країна", value: vm.weekend.meeting.countryName)
        LabeledContent("Місце", value: vm.weekend.meeting.location)
        LabeledContent("Траса", value: vm.weekend.meeting.circuitShortName)
        LabeledContent("Старт гонки") {
            Text(vm.weekend.race.dateStart, format: .dateTime.day().month(.wide).year().hour().minute())
        }
        LabeledContent("Час на трасі", value: raceTimeAtTrack)
    }

    private var raceTimeAtTrack: String {
        var style = Date.FormatStyle(date: .omitted, time: .shortened)
        style.timeZone = vm.weekend.race.trackTimeZone
        return vm.weekend.race.dateStart.formatted(style)
    }

    // MARK: - Погода

    @ViewBuilder
    private var weatherContent: some View {
        if let weather = vm.weather {
            LabeledContent("Повітря", value: text(weather.airTemperature, "°C"))
            LabeledContent("Траса", value: text(weather.trackTemperature, "°C"))
            LabeledContent("Вологість", value: text(weather.humidity, "%"))
            LabeledContent("Вітер", value: text(weather.windSpeed, "м/с"))
            LabeledContent("Опади", value: weather.isRaining ? "Був дощ" : "Без опадів")
        } else if vm.isLoading {
            ProgressView()
        } else {
            Text("Немає даних. OpenF1 записує погоду під час сесій і не надає прогнозу.")
                .foregroundStyle(Theme.secondaryText)
        }
    }

    private func text(_ value: Double?, _ unit: String) -> String {
        guard let value else { return "—" }
        return String(format: "%.1f", value) + " " + unit
    }

    // MARK: - Результат

    @ViewBuilder
    private var resultContent: some View {
        if !vm.isFinished {
            Text("Гонка ще не відбулась.").foregroundStyle(Theme.secondaryText)
        } else if vm.isLoading && vm.results.isEmpty {
            ProgressView()
        } else if vm.results.isEmpty {
            Text("Результати ще недоступні.").foregroundStyle(Theme.secondaryText)
        } else {
            if let winner = vm.winner {
                Label {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Переможець")
                            .font(.caption)
                            .foregroundStyle(Theme.secondaryText)
                        Text(winner.driverName).font(.headline)
                        if let time = winner.result.raceTimeText {
                            Text(time).font(.caption).monospacedDigit()
                        }
                    }
                } icon: {
                    Image(systemName: "trophy.fill").foregroundStyle(.yellow)
                }
            }

            ForEach(vm.results) { row in
                HStack {
                    Text(row.result.statusText)
                        .bold()
                        .foregroundStyle(Theme.accent)
                        .frame(width: 44, alignment: .leading)
                    Text(row.driverName)
                    Spacer()
                    Text(row.result.raceTimeText ?? "")
                        .font(.caption)
                        .monospacedDigit()
                        .foregroundStyle(Theme.secondaryText)
                }
            }
        }
    }
}
