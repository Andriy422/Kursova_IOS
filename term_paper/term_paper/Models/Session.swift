import Foundation

struct Session: Decodable, Identifiable, Hashable {
    let sessionKey: Int
    let meetingKey: Int
    let sessionName: String
    let sessionType: String
    let dateStart: Date
    let dateEnd: Date
    let gmtOffset: String
    let isCancelled: Bool

    var id: Int { sessionKey }

    var trackTimeZone: TimeZone {
        let parts = gmtOffset.split(separator: ":")
        guard parts.count >= 2, let hours = Int(parts[0]), let minutes = Int(parts[1]) else { return .gmt }
        let sign = gmtOffset.hasPrefix("-") ? -1 : 1
        return TimeZone(secondsFromGMT: hours * 3600 + sign * minutes * 60) ?? .gmt
    }
}
