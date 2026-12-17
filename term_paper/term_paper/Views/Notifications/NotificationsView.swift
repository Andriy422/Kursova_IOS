import SwiftUI

struct NotificationsView: View {
    @Environment(MeetingsViewModel.self) private var calendar
    @Environment(RemindersViewModel.self) private var reminders
    @Environment(\.scenePhase) private var scenePhase

    private var enabledWeekends: [RaceWeekend] {
        calendar.weekends.upcoming().filter { reminders.isReminderEnabled(for: $0) }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 12) {
                        AppHeaderView(title: "Сповіщення")
                        
                        if reminders.areNotificationsDenied {
                            deniedBanner
                        }

                        if enabledWeekends.isEmpty {
                            Text("У вас немає активних нагадувань.")
                                .foregroundStyle(Theme.secondaryText)
                        } else {
                            ForEach(enabledWeekends) { weekend in
                                MeetingRowView(weekend: weekend)
                            }
                        }
                    }
                    .padding(.horizontal, Theme.screenPadding)
                    .padding(.bottom, 24)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .task { await reminders.refreshAuthorizationStatus() }
            .onChange(of: scenePhase) { phase in
                if phase == .active { Task { await reminders.refreshAuthorizationStatus() } }
            }
        }
    }

    private var deniedBanner: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "bell.slash.fill")
                .font(.title3)
                .foregroundStyle(.orange)

            VStack(alignment: .leading, spacing: 8) {
                Text("Сповіщення вимкнені")
                    .font(.headline)
                    .foregroundStyle(.white)
                Text("Нагадування про гонки не надходитимуть, доки ви не ввімкнете сповіщення для додатку в налаштуваннях iPhone.")
                    .font(.subheadline)
                    .foregroundStyle(Theme.secondaryText)
                Button("Відкрити налаштування") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
                .font(.subheadline.weight(.semibold))
                .tint(Theme.accent)
            }
        }
        .cardStyle(stripe: .orange)
    }
}
