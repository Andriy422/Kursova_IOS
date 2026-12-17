import SwiftUI
import Observation

@MainActor
@Observable
final class RemindersViewModel {
    private(set) var enabledMeetingKeys: Set<Int> = []
    var isPermissionAlertPresented = false
    var errorMessage: String?
    private(set) var areNotificationsDenied = false

    private let notifications: NotificationScheduling
    private static let identifierPrefix = "race-reminder-"

    init(notifications: NotificationScheduling = NotificationManager()) {
        self.notifications = notifications
    }

    func isReminderEnabled(for weekend: RaceWeekend) -> Bool {
        enabledMeetingKeys.contains(weekend.meeting.meetingKey)
    }

    func setReminder(_ isEnabled: Bool, for weekend: RaceWeekend) async {
        let meetingKey = weekend.meeting.meetingKey
        errorMessage = nil

        guard isEnabled else {
            notifications.cancelNotification(identifier: Self.identifier(for: meetingKey))
            enabledMeetingKeys.remove(meetingKey)
            return
        }

        guard await notifications.requestAuthorizationIfNeeded() else {
            isPermissionAlertPresented = true
            return
        }

        do {
            try await scheduleReminder(for: weekend)
            enabledMeetingKeys.insert(meetingKey)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func refreshAuthorizationStatus() async {
        areNotificationsDenied = await notifications.isAuthorizationDenied()
    }
    
    func refreshEnabledReminders() async {
        let identifiers = await notifications.scheduledNotificationIdentifiers(withPrefix: Self.identifierPrefix)
        enabledMeetingKeys = Set(identifiers.compactMap(Self.meetingKey(fromIdentifier:)))
    }

    func sync(with weekends: [RaceWeekend]) async {
        guard !weekends.isEmpty else { return }
        await refreshEnabledReminders()

        let upcoming = weekends.upcoming()
        for meetingKey in Array(enabledMeetingKeys) {
            let weekend = upcoming.first { $0.meeting.meetingKey == meetingKey }
            if let weekend, weekend.isReminderAvailable {
                try? await scheduleReminder(for: weekend)
            } else {
                notifications.cancelNotification(identifier: Self.identifier(for: meetingKey))
                enabledMeetingKeys.remove(meetingKey)
            }
        }
    }

    private func scheduleReminder(for weekend: RaceWeekend) async throws {
        try await notifications.scheduleNotification(
            identifier: Self.identifier(for: weekend.meeting.meetingKey),
            title: weekend.meeting.meetingName,
            body: "Старт гонки через годину · \(weekend.meeting.circuitShortName), \(weekend.meeting.countryName)",
            fireDate: weekend.reminderDate
        )
    }

    private static func identifier(for meetingKey: Int) -> String {
        "\(identifierPrefix)\(meetingKey)"
    }

    private static func meetingKey(fromIdentifier identifier: String) -> Int? {
        Int(identifier.dropFirst(identifierPrefix.count))
    }
}
