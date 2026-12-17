import UserNotifications

protocol NotificationScheduling {
    func requestAuthorizationIfNeeded() async -> Bool
    func scheduleNotification(identifier: String, title: String, body: String, fireDate: Date) async throws
    func cancelNotification(identifier: String)
    func scheduledNotificationIdentifiers(withPrefix prefix: String) async -> [String]
    func isAuthorizationDenied() async -> Bool
}

enum NotificationError: LocalizedError {
    case fireDateInPast

    var errorDescription: String? {
        switch self {
        case .fireDateInPast: return "Час нагадування вже минув."
        }
    }
}

final class NotificationManager: NotificationScheduling {
    private let center = UNUserNotificationCenter.current()
    private let foregroundDelegate = ForegroundNotificationDelegate()

    init() {
        center.delegate = foregroundDelegate
        
    }

    func requestAuthorizationIfNeeded() async -> Bool {
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .notDetermined:
            return (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        default:
            return false
        }
    }
    
    func isAuthorizationDenied() async -> Bool {
        await center.notificationSettings().authorizationStatus == .denied
    }
    // Реєструє одноразове локальне push-сповіщення
    func scheduleNotification(identifier: String, title: String, body: String, fireDate: Date) async throws {
        let interval = fireDate.timeIntervalSinceNow
        // Захист від планування тригера в минулому
        guard interval > 1 else { throw NotificationError.fireDateInPast }

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        try await center.add(request)
    }

    func cancelNotification(identifier: String) {
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
    }

    func scheduledNotificationIdentifiers(withPrefix prefix: String) async -> [String] {
        let requests = await center.pendingNotificationRequests()
        return requests.map(\.identifier).filter { $0.hasPrefix(prefix) }
    }
}

final class ForegroundNotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}
