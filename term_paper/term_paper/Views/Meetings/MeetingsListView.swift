import SwiftUI

struct MeetingsListView: View {
    @Environment(MeetingsViewModel.self) private var calendar
    @Environment(RemindersViewModel.self) private var reminders
    
    private enum Scope: String, CaseIterable, Identifiable {
        case upcoming = "Майбутні"
        case past = "Минулі"
        var id: String { rawValue }
    }

    @State private var scope: Scope = .upcoming

    private var shownWeekends: [RaceWeekend] {
        switch scope {
        case .upcoming: return calendar.weekends.filter { $0.race.dateEnd >= Date() }
        case .past: return Array(calendar.weekends.finished().reversed())
        }
    }

    var body: some View {
        @Bindable var reminders = reminders
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()
                content
            }
            .toolbar(.hidden, for: .navigationBar)
            .task { if calendar.weekends.isEmpty { await calendar.load() } }
        }
        .alert("Сповіщення вимкнені", isPresented: $reminders.isPermissionAlertPresented) {
            Button("Налаштування") { openSystemSettings() }
            Button("Скасувати", role: .cancel) {}
        } message: {
            Text("Дозволь сповіщення для додатку в налаштуваннях iPhone, щоб отримувати нагадування про гонки.")
        }
        .alert("Не вдалося увімкнути нагадування", isPresented: isErrorPresented) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(reminders.errorMessage ?? "")
        }
    }

    @ViewBuilder
    private var content: some View {
        if calendar.isLoading && calendar.weekends.isEmpty {
            ProgressView("Завантаження…")
        } else if let error = calendar.errorMessage, calendar.weekends.isEmpty {
            ContentUnavailableView {
                Label("Помилка завантаження", systemImage: "wifi.exclamationmark")
            } description: {
                Text(error)
            } actions: {
                Button("Повторити") { Task { await calendar.load() } }
            }
        } else if calendar.weekends.isEmpty {
            ContentUnavailableView("Немає даних", systemImage: "calendar")
        } else {
            weekendsList
        }
    }

    private var weekendsList: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 12) {
                AppHeaderView(title: "Сезон \(seasonYear)")

                Picker("Гонки", selection: $scope) {
                    ForEach(Scope.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)

                if shownWeekends.isEmpty {
                    Text(scope == .upcoming ? "Більше немає запланованих гонок." : "Завершених гонок ще немає.")
                        .foregroundStyle(Theme.secondaryText)
                        .padding(.top, 8)
                }

                ForEach(shownWeekends) { weekend in
                    NavigationLink {
                        RaceDetailView(weekend: weekend)
                    } label: {
                        MeetingRowView(weekend: weekend, isNext: weekend.id == calendar.nextRace?.id)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, Theme.screenPadding)
            .padding(.bottom, 24)
        }
        .refreshable { await calendar.load() }
    }
    private var seasonYear: Int {
        Calendar.current.component(.year, from: Date())
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text.uppercased())
            .font(.caption.weight(.semibold))
            .foregroundStyle(Theme.secondaryText)
            .padding(.top, 8)
    }

    private var isErrorPresented: Binding<Bool> {
        Binding(
            get: { reminders.errorMessage != nil },
            set: { if !$0 { reminders.errorMessage = nil } }
        )
    }

    private func openSystemSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}
