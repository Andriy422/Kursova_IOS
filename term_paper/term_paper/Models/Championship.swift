import Foundation

struct DriverChampionship: Decodable, Hashable {
    let driverNumber: Int
    let positionCurrent: Int?
    let positionStart: Int?
    let pointsCurrent: Double?
    let pointsStart: Double?
}

struct TeamChampionship: Decodable, Hashable {
    let teamName: String
    let positionCurrent: Int?
    let positionStart: Int?
    let pointsCurrent: Double?
    let pointsStart: Double?
}
