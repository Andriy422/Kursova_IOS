import SwiftUI

struct StandingRow: Identifiable {
    let id: String
    let position: Int
    let title: String
    let subtitle: String?
    let points: Double
    let positionChange: Int
    let color: Color
    let imageURL: URL?

    var pointsText: String {
        points.truncatingRemainder(dividingBy: 1) == 0 ? String(Int(points)) : String(format: "%.1f", points)
    }
}

@MainActor
@Observable
final class StandingsViewModel {
    private(set) var driverRows: [StandingRow] = []
    private(set) var teamRows: [StandingRow] = []
    private(set) var isLoading = true
    private(set) var errorMessage: String?
    /// Гонка, після якої показано залік.
    private(set) var basedOnRace: RaceWeekend?

    private let service: F1ServiceProtocol

    init(service: F1ServiceProtocol? = nil) {
        self.service = service ?? F1Service()
    }

    
    func load(using weekends: [RaceWeekend]) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            for race in weekends.finished().reversed().prefix(2) {
                let sessionKey = race.race.sessionKey

                let driverStandings = try await service.fetchDriverChampionship(sessionKey: sessionKey)
                guard !driverStandings.isEmpty else { continue }

                let teamStandings = try await service.fetchTeamChampionship(sessionKey: sessionKey)
                let roster = try await service.fetchDrivers(sessionKey: sessionKey)

                driverRows = Self.makeDriverRows(from: driverStandings, roster: roster)
                teamRows = Self.makeTeamRows(from: teamStandings, roster: roster)
                basedOnRace = race
                return
            }

            driverRows = []
            teamRows = []
            basedOnRace = nil
        } catch {
            if !error.isCancellation {
                errorMessage = error.localizedDescription
            }
        }
    }

    private static func makeDriverRows(from standings: [DriverChampionship], roster: [Driver]) -> [StandingRow] {
        let driverByNumber = Dictionary(roster.map { ($0.driverNumber, $0) }, uniquingKeysWith: { first, _ in first })

        return standings
            .compactMap { standing -> StandingRow? in
                guard let position = standing.positionCurrent else { return nil }
                let driver = driverByNumber[standing.driverNumber]
                return StandingRow(
                    id: "driver-\(standing.driverNumber)",
                    position: position,
                    title: driver?.displayName ?? "#\(standing.driverNumber)",
                    subtitle: driver?.teamName,
                    points: standing.pointsCurrent ?? 0,
                    positionChange: positionChange(start: standing.positionStart, current: position),
                    color: driver?.teamColor ?? .gray,
                    imageURL: driver?.headshotImageURL
                )
            }
            .sorted { $0.position < $1.position }
    }

    private static func makeTeamRows(from standings: [TeamChampionship], roster: [Driver]) -> [StandingRow] {
        var colourByTeam: [String: String] = [:]
        for driver in roster {
            if let team = driver.teamName, let colour = driver.teamColour, colourByTeam[team] == nil {
                colourByTeam[team] = colour
            }
        }

        return standings
            .compactMap { standing -> StandingRow? in
                guard let position = standing.positionCurrent else { return nil }
                return StandingRow(
                    id: "team-\(standing.teamName)",
                    position: position,
                    title: standing.teamName,
                    subtitle: nil,
                    points: standing.pointsCurrent ?? 0,
                    positionChange: positionChange(start: standing.positionStart, current: position),
                    color: Color(hex: colourByTeam[standing.teamName] ?? "888888"),
                    imageURL: nil
                )
            }
            .sorted { $0.position < $1.position }
    }

    private static func positionChange(start: Int?, current: Int) -> Int {
        guard let start else { return 0 }
        return start - current
    }
}
