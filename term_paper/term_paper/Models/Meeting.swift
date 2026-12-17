import Foundation

struct Meeting: Decodable, Identifiable, Hashable {
    let meetingKey: Int
    let meetingName: String
    let location: String
    let countryName: String
    let countryFlag: URL?
    let circuitShortName: String
    let circuitImage: URL?
    let dateStart: Date
    let dateEnd: Date
    let gmtOffset: String
    let isCancelled: Bool

    var id: Int { meetingKey }
}
