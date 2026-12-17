import Foundation

struct RaceWeekend: Identifiable {
    let meeting: Meeting
    let race: Session

    var id: Int { meeting.id }
}

extension Array where Element == RaceWeekend {
    func finished(before date: Date = Date()) -> [RaceWeekend] {
        filter { $0.race.dateEnd < date }
    }

    func upcoming(after date: Date = Date()) -> [RaceWeekend] {
        filter { $0.race.dateStart > date }
    }
}

extension RaceWeekend {
    static let reminderLeadTime: TimeInterval = 60 * 60   

    var reminderDate: Date {
        race.dateStart.addingTimeInterval(-Self.reminderLeadTime)
    }

    var isReminderAvailable: Bool {
        reminderDate > Date()
    }
}
