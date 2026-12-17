import SwiftUI
import Observation

enum QualifyingState {
    case loading
    case notHeldYet(Date?)
    case noData
    case result(SessionResult)
}

@MainActor
@Observable
final class DriverDetailViewModel {
    private(set) var lastRaces: [RaceStats] = []
    private(set) var qualifyingState: QualifyingState = .loading
    private(set) var isLoading = true
    private(set) var errorMessage: String?

    let driver: Driver
    private let service: F1ServiceProtocol

    init(driver: Driver, service: F1ServiceProtocol = F1Service()) {
        self.driver = driver
        self.service = service
    }

    func load(weekends: [RaceWeekend]) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        await loadLastRaces(from: weekends)
        await loadQualifying(from: weekends)
    }

    private func loadLastRaces(from weekends: [RaceWeekend]) async {
        let recent = weekends.finished().suffix(3)
        do {
            var stats: [RaceStats] = []
            for weekend in recent {
                let result = try await service.fetchResult(
                    sessionKey: weekend.race.sessionKey,
                    driverNumber: driver.driverNumber
                )
                stats.append(RaceStats(weekend: weekend, result: result))
            }
            lastRaces = stats.reversed()
        } catch {
            report(error)
        }
    }
    // Завантажує результати кваліфікації для найближчого майбутнього етапу, перевіряючи, чи сесія вже завершилась.
    private func loadQualifying(from weekends: [RaceWeekend]) async {
        guard let nextWeekend = weekends.upcoming().first else {
            qualifyingState = .noData
            return
        }

        do {
            let sessions = try await service.fetchSessions(
                meetingKey: nextWeekend.meeting.meetingKey,
                name: .qualifying
            )
            guard let session = sessions.first else {
                qualifyingState = .notHeldYet(nil)
                return
            }
            guard session.dateEnd < Date() else {
                qualifyingState = .notHeldYet(session.dateStart)
                return
            }

            let result = try await service.fetchResult(
                sessionKey: session.sessionKey,
                driverNumber: driver.driverNumber
            )
            qualifyingState = result.map { .result($0) } ?? .noData
        } catch {
            if !error.isCancellation { qualifyingState = .noData }
            report(error)
        }
    }

    private func report(_ error: Error) {
        guard !error.isCancellation else { return }
        errorMessage = error.localizedDescription
    }
}
