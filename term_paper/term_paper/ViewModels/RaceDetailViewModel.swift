
import SwiftUI
import Observation

struct RaceResultRow: Identifiable {
    let result: SessionResult
    let driver: Driver?

    var id: Int { result.driverNumber }
    var driverName: String { driver?.displayName ?? "#\(result.driverNumber)" }
}

@MainActor
@Observable
final class RaceDetailViewModel {
    private(set) var results: [RaceResultRow] = []
    private(set) var weather: WeatherSample?
    private(set) var isLoading = true
    private(set) var errorMessage: String?

    let weekend: RaceWeekend
    private let service: F1ServiceProtocol

    init(weekend: RaceWeekend, service: F1ServiceProtocol? = nil) {
        self.weekend = weekend
        self.service = service ?? F1Service()
    }

    var isFinished: Bool { weekend.race.dateEnd < Date() }

    var winner: RaceResultRow? {
        results.first { $0.result.position == 1 }
    }

    func load() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        let sessionKey = weekend.race.sessionKey

        
        if weekend.race.dateStart <= Date() {
            weather = (try? await service.fetchWeather(sessionKey: sessionKey))?.first
        }

        guard isFinished else { return }

        do {
            let rawResults = try await service.fetchResults(sessionKey: sessionKey)
            let drivers = try await service.fetchDrivers(sessionKey: sessionKey)
            let driverByNumber = Dictionary(drivers.map { ($0.driverNumber, $0) }, uniquingKeysWith: { first, _ in first })

            results = rawResults
                .sorted { ($0.position ?? Int.max) < ($1.position ?? Int.max) }
                .map { RaceResultRow(result: $0, driver: driverByNumber[$0.driverNumber]) }
        } catch {
            if !error.isCancellation {
                errorMessage = error.localizedDescription
            }
        }
    }
}
