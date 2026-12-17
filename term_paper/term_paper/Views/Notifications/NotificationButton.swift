import SwiftUI

struct NotificationButton: View {
    @Environment(RemindersViewModel.self) private var reminders
    let weekend: RaceWeekend

    var body: some View {
        if weekend.isReminderAvailable {
            Toggle(isOn: isEnabled) {
                Label("Нагадати за годину до гонки", systemImage: "bell")
            }
            .labelsHidden()
            .tint(Theme.accent)
        }
    }

    private var isEnabled: Binding<Bool> {
        Binding(
            get: { reminders.isReminderEnabled(for: weekend) },
            set: { newValue in
                Task { await reminders.setReminder(newValue, for: weekend) }
            }
        )
    }
}
