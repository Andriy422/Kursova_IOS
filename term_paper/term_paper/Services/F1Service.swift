import Foundation

protocol F1ServiceProtocol {
    func fetchMeetings(year: Int) async throws -> [Meeting]
    func fetchRaceSessions(year: Int) async throws -> [Session]
    func fetchSessions(meetingKey: Int, name: SessionName) async throws -> [Session]
    func fetchDrivers(sessionKey: Int) async throws -> [Driver]
    func fetchResult(sessionKey: Int, driverNumber: Int) async throws -> SessionResult?
    func fetchResults(sessionKey: Int) async throws -> [SessionResult]
    func fetchWeather(sessionKey: Int) async throws -> [WeatherSample]
    func fetchDriverChampionship(sessionKey: Int) async throws -> [DriverChampionship]
    func fetchTeamChampionship(sessionKey: Int) async throws -> [TeamChampionship]
}

struct F1Service: F1ServiceProtocol {
    func fetchMeetings(year: Int) async throws -> [Meeting] {
        try await NetworkManager.shared.fetch("meetings", query: ["year": "\(year)"])
    }
    func fetchDriverChampionship(sessionKey: Int) async throws -> [DriverChampionship] {
        try await NetworkManager.shared.fetch("championship_drivers", query: ["session_key": "\(sessionKey)"])
    }

    func fetchTeamChampionship(sessionKey: Int) async throws -> [TeamChampionship] {
        try await NetworkManager.shared.fetch("championship_teams", query: ["session_key": "\(sessionKey)"])
    }
    func fetchResults(sessionKey: Int) async throws -> [SessionResult] {
        try await NetworkManager.shared.fetch("session_result", query: ["session_key": "\(sessionKey)"])
    }

    func fetchWeather(sessionKey: Int) async throws -> [WeatherSample] {
        try await NetworkManager.shared.fetch("weather", query: ["session_key": "\(sessionKey)"])
    }

    func fetchRaceSessions(year: Int) async throws -> [Session] {
        try await NetworkManager.shared.fetch(
            "sessions",
            query: ["year": "\(year)", "session_name": SessionName.race.rawValue]
        )
    }

    func fetchSessions(meetingKey: Int, name: SessionName) async throws -> [Session] {
        try await NetworkManager.shared.fetch(
            "sessions",
            query: ["meeting_key": "\(meetingKey)", "session_name": name.rawValue]
        )
    }

    func fetchDrivers(sessionKey: Int) async throws -> [Driver] {
        try await NetworkManager.shared.fetch("drivers", query: ["session_key": "\(sessionKey)"])
    }

    func fetchResult(sessionKey: Int, driverNumber: Int) async throws -> SessionResult? {
        let results: [SessionResult] = try await NetworkManager.shared.fetch(
            "session_result",
            query: ["session_key": "\(sessionKey)", "driver_number": "\(driverNumber)"]
        )
        return results.first
        
    }
}
