import Foundation

enum ResultValue: Decodable, Hashable {
    case number(Double)
    case text(String)
    case list([ResultValue?])

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let value = try? container.decode(Double.self) {
            self = .number(value)
        } else if let value = try? container.decode(String.self) {
            self = .text(value)
        } else if let value = try? container.decode([ResultValue?].self) {
            self = .list(value)
        } else {
            throw DecodingError.typeMismatch(
                ResultValue.self,
                .init(codingPath: decoder.codingPath, debugDescription: "Unsupported result value")
            )
        }
    }
}

struct SessionResult: Decodable, Hashable {
    let driverNumber: Int
    let sessionKey: Int
    let position: Int?
    let dnf: Bool?
    let dns: Bool?
    let dsq: Bool?
    let numberOfLaps: Int?
    let duration: ResultValue?
    let gapToLeader: ResultValue?
}
