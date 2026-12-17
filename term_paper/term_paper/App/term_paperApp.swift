import SwiftUI

@main
struct term_paperApp: App {
    @State private var calendar = MeetingsViewModel()
    @State private var reminders = RemindersViewModel()
    
    var body: some Scene {
        WindowGroup {
            TabView {
                MeetingsListView()
                    .tabItem { Label("Календар", systemImage: "calendar") }
                DriversListView()
                    .tabItem { Label("Пілоти", systemImage: "person.3") }
                StandingsView()
                    .tabItem { Label("Залік", systemImage: "trophy") }
                NotificationsView()
                    .tabItem { Label("Сповіщення", systemImage: "bell") }
                
            }
                    .tint(Theme.accent)
                    .preferredColorScheme(.dark)
                    .environment(calendar)
                    .environment(reminders)
                    .task { await reminders.refreshEnabledReminders() }
            // Щойно календар оновиться з API, автоматично актуалізуємо час або видаляємо застарілі нагадування
                    .task(id: calendar.lastUpdated) {
                        guard calendar.lastUpdated != nil else { return }
                        await reminders.sync(with: calendar.weekends)
                    }
            }
        }
    }

