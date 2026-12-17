import SwiftUI

struct DriversListView: View {
    @Environment(MeetingsViewModel.self) private var calendar
    @State private var vm = DriversViewModel()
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
    private enum SortOption: String, CaseIterable, Identifiable {
        case team = "Команда"
        case number = "Номер"
        case surname = "Прізвище"
        var id: String { rawValue }
    }

    @State private var sortOption: SortOption = .team

    private var sortedDrivers: [Driver] {
        switch sortOption {
        case .team:
            return vm.drivers
        case .number:
            return vm.drivers.sorted { $0.driverNumber < $1.driverNumber }
        case .surname:
            return vm.drivers.sorted {
                ($0.lastName ?? $0.displayName).localizedCaseInsensitiveCompare($1.lastName ?? $1.displayName) == .orderedAscending
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        if (vm.isLoading || calendar.isLoading) && vm.drivers.isEmpty {
            ProgressView("Завантаження…")
        } else if let error = vm.errorMessage ?? calendar.errorMessage {
            ContentUnavailableView("Помилка", systemImage: "wifi.exclamationmark", description: Text(error))
        } else if vm.drivers.isEmpty {
            ContentUnavailableView("Немає даних", systemImage: "person.3")
        } else {
            driversList
        }
    }

    private var driversList: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 12) {
                AppHeaderView(title: "Пілоти")
                Picker("Сортування", selection: $sortOption) {
                    ForEach(SortOption.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)

                ForEach(sortedDrivers) { driver in
                    NavigationLink {
                        DriverDetailView(driver: driver)
                    } label: {
                        DriverRowView(driver: driver)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, Theme.screenPadding)
            .padding(.bottom, 24)
        }
    }
}

private struct DriverRowView: View {
    let driver: Driver

    var body: some View {
        HStack(spacing: 12) {
            DriverAvatarView(url: driver.headshotImageURL, size: 48)

            VStack(alignment: .leading, spacing: 2) {
                Text(driver.displayName)
                    .font(.headline)
                    .foregroundStyle(.white)
                Text(driver.teamName ?? "")
                    .font(.caption)
                    .foregroundStyle(Theme.secondaryText)
            }

            Spacer()

            Text("#\(driver.driverNumber)")
                .font(.headline)
                .foregroundStyle(driver.teamColor)
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Theme.secondaryText)
        }
        .cardStyle(stripe: driver.teamColor)
    }
}
