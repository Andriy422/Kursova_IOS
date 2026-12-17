import SwiftUI

struct DriverDetailView: View {
    @Environment(MeetingsViewModel.self) private var calendar
    @State private var vm: DriverDetailViewModel

    init(driver: Driver) {
        _vm = State(initialValue: DriverDetailViewModel(driver: driver))
    }

    var body: some View {
        List {
            Section { header }
                .listRowBackground(Theme.card)

            if let error = vm.errorMessage {
                Section { Text(error).foregroundStyle(.red) }
                    .listRowBackground(Theme.card)
            }

            Section("Кваліфікація перед наступною гонкою") { qualifyingContent }
                .listRowBackground(Theme.card)

            Section("Останні гонки") {
                if vm.isLoading && vm.lastRaces.isEmpty {
                    ProgressView()
                } else {
                    LastRacesSummaryView(stats: vm.lastRaces)
                }
            }
            .listRowBackground(Theme.card)
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle(vm.driver.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Theme.background, for: .navigationBar)
        .task(id: calendar.weekends.count) { await vm.load(weekends: calendar.weekends) }
    }

    private var header: some View {
        HStack(spacing: 16) {
            DriverAvatarView(url: vm.driver.headshotImageURL, size: 72)

            VStack(alignment: .leading, spacing: 4) {
                Text(vm.driver.teamName ?? "")
                    .foregroundStyle(Theme.secondaryText)
                Text("#\(vm.driver.driverNumber)")
                    .font(.title2.bold())
                    .foregroundStyle(vm.driver.teamColor)
            }
        }
    }

    @ViewBuilder
    private var qualifyingContent: some View {
        switch vm.qualifyingState {
        case .loading:
            ProgressView()
        case .notHeldYet(let date):
            if let date {
                Text("Ще не відбулась. Заплановано: \(date.formatted(date: .abbreviated, time: .shortened))")
                    .foregroundStyle(Theme.secondaryText)
            } else {
                Text("Ще не відбулась").foregroundStyle(Theme.secondaryText)
            }
        case .noData:
            Text("Немає даних").foregroundStyle(Theme.secondaryText)
        case .result(let result):
            LabeledContent("Позиція", value: result.statusText)
            ForEach(Array(result.qualifyingTimes.enumerated()), id: \.offset) { index, time in
                LabeledContent("Q\(index + 1)", value: time)
            }
        }
    }
}
