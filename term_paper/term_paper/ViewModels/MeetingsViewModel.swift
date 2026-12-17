import SwiftUI
import Observation

// Керує завантаженням і підготовкою календаря сезону. Ізольований у MainActor для безпечного оновлення UI.
@MainActor
@Observable
final class MeetingsViewModel {
    private(set) var weekends: [RaceWeekend] = []
    private(set) var isLoading = true
    private(set) var errorMessage: String?
    private(set) var lastUpdated: Date?
    private let service: F1ServiceProtocol

    init(service: F1ServiceProtocol = F1Service()) {
        self.service = service
    }

    var nextRace: RaceWeekend? {
        weekends.upcoming().first
    }

    func load() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        let year = Calendar.current.component(.year, from: Date())
        do {
            let meetings = try await service.fetchMeetings(year: year)
            let races = try await service.fetchRaceSessions(year: year)
            weekends = Self.makeWeekends(meetings: meetings, races: races)
            lastUpdated = Date()
        } catch {
            if !error.isCancellation {
                errorMessage = error.localizedDescription
            }
        }
    }

    private static func makeWeekends(meetings: [Meeting], races: [Session]) -> [RaceWeekend] {
        let raceByMeeting = Dictionary(races.map { ($0.meetingKey, $0) }, uniquingKeysWith: { first, _ in first })
        return meetings
            .filter { !$0.isCancelled }
            .compactMap { meeting in
                raceByMeeting[meeting.meetingKey].map { RaceWeekend(meeting: meeting, race: $0) }
            }
            .sorted { $0.race.dateStart < $1.race.dateStart }
    }
}
