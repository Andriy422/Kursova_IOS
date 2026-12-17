import Foundation

extension SessionResult {
    var statusText: String {
        if dsq == true { return "DSQ" }
        if dns == true { return "DNS" }
        if dnf == true { return "DNF" }
        if let position { return "P\(position)" }
        return "—"
    }

    var gapText: String? {
        switch gapToLeader {
        case .number(let seconds):
            return seconds == 0 ? nil : String(format: "+%.3f", seconds)
        case .text(let text):
            return text
        default:
            return nil
        }
    }

    var qualifyingTimes: [String] {
        guard case .list(let items) = duration else { return [] }
        return items.map { item in
            if case .number(let seconds) = item { return Self.lapTimeText(seconds) }
            return "—"
        }
    }
    // Переводить секунди у формат часу кола автоспорту
    private static func lapTimeText(_ seconds: Double) -> String {
        let totalMilliseconds = Int((seconds * 1000).rounded())
        let minutes = totalMilliseconds / 60_000
        let secs = (totalMilliseconds / 1000) % 60
        let milliseconds = totalMilliseconds % 1000
        return String(format: "%d:%02d.%03d", minutes, secs, milliseconds)
    }
    
    var raceTimeText: String? {
        if position == 1, case .number(let seconds) = duration {
            return Self.totalTimeText(seconds)
        }
        return gapText
    }

    private static func totalTimeText(_ seconds: Double) -> String {
        let totalMilliseconds = Int((seconds * 1000).rounded())
        let hours = totalMilliseconds / 3_600_000
        let minutes = (totalMilliseconds / 60_000) % 60
        let secs = (totalMilliseconds / 1000) % 60
        let milliseconds = totalMilliseconds % 1000
        return String(format: "%d:%02d:%02d.%03d", hours, minutes, secs, milliseconds)
    }
}
