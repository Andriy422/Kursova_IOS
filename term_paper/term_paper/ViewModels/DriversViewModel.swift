import SwiftUI
import Observation

@MainActor
@Observable
final class DriversViewModel {
    private(set) var drivers: [Driver] = []
    private(set) var isLoading = true
    private(set) var errorMessage: String?

    private let service: F1ServiceProtocol

    init(service: F1ServiceProtocol = F1Service()) {
        self.service = service
    }


    func load(using weekends: [RaceWeekend]) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        guard let lastRace = weekends.finished().last else {
            drivers = []
            return
        }

        do {
            let fetched = try await service.fetchDrivers(sessionKey: lastRace.race.sessionKey)
            // Відфільтровуємо можливі дублікати пілотів за номером за O(N) через Set та сортуємо за командою
            var seenNumbers = Set<Int>()
            drivers = fetched
                .filter { seenNumbers.insert($0.driverNumber).inserted }  
                .sorted { ($0.teamName ?? "", $0.driverNumber) < ($1.teamName ?? "", $1.driverNumber) }
        } catch {
            if !error.isCancellation {
                errorMessage = error.localizedDescription
            }
        }
    }
}
