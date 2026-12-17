import SwiftUI

struct StandingsView: View {
    private enum Mode: String, CaseIterable, Identifiable {
        case drivers = "Гонщики"
        case teams = "Команди"
        var id: String { rawValue }
    }

    @Environment(MeetingsViewModel.self) private var calendar
    @State private var vm = StandingsViewModel()
    @State private var mode: Mode = .drivers

    private var rows: [StandingRow] {
        mode == .drivers ? vm.driverRows : vm.teamRows
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()
                content
            }
            .toolbar(.hidden, for: .navigationBar)
            .task(id: calendar.weekends.count) { await vm.load(using: calendar.weekends) }
        }
    }

    @ViewBuilder
    private var content: some View {
        if (vm.isLoading || calendar.isLoading) && vm.driverRows.isEmpty && vm.teamRows.isEmpty {
            ProgressView("Завантаження…")
        } else if let error = vm.errorMessage {
            ContentUnavailableView("Помилка", systemImage: "wifi.exclamationmark", description: Text(error))
        } else if vm.driverRows.isEmpty && vm.teamRows.isEmpty {
            ContentUnavailableView(
                "Немає даних",
                systemImage: "trophy",
                description: Text("Залік з'явиться, коли OpenF1 опублікує дані після гонки.")
            )
        } else {
            standingsList
        }
    }

    private var standingsList: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 12) {
                AppHeaderView(title: "Залік")

                Picker("Залік", selection: $mode) {
                    ForEach(Mode.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)

                if let race = vm.basedOnRace {
                    Text("Фінальна гонка: \(race.meeting.meetingName)")
                        .font(.caption)
                        .foregroundStyle(Theme.secondaryText)
                }

                ForEach(rows) { row in
                    StandingRowView(row: row, showsAvatar: mode == .drivers)
                }
            }
            .padding(.horizontal, Theme.screenPadding)
            .padding(.bottom, 24)
        }
        .refreshable { await vm.load(using: calendar.weekends) }
    }
}

private struct StandingRowView: View {
    let row: StandingRow
    let showsAvatar: Bool

    var body: some View {
        HStack(spacing: 12) {
            Text("\(row.position)")
                .font(.title3.weight(.bold))
                .foregroundStyle(positionColor)
                .frame(width: 32)

            if showsAvatar {
                DriverAvatarView(url: row.imageURL, size: 44)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(row.title)
                    .font(.headline)
                    .foregroundStyle(.white)
                if let subtitle = row.subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(Theme.secondaryText)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(row.pointsText)
                    .font(.headline)
                    .monospacedDigit()
                    .foregroundStyle(.white)
                Text("очок")
                    .font(.caption2)
                    .foregroundStyle(Theme.secondaryText)
                changeLabel
            }
        }
        .cardStyle(stripe: row.color)
    }

    private var positionColor: Color {
        switch row.position {
        case 1: return .yellow
        case 2: return Color(white: 0.75)
        case 3: return Color(red: 0.80, green: 0.50, blue: 0.20)
        default: return .white
        }
    }

    @ViewBuilder
    private var changeLabel: some View {
        if row.positionChange > 0 {
            Label("\(row.positionChange)", systemImage: "arrow.up")
                .font(.caption2)
                .foregroundStyle(.green)
        } else if row.positionChange < 0 {
            Label("\(-row.positionChange)", systemImage: "arrow.down")
                .font(.caption2)
                .foregroundStyle(.red)
        }
    }
}
