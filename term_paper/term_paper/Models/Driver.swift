import Foundation

struct Driver: Decodable, Identifiable, Hashable {
    let driverNumber: Int
    let fullName: String?
    let firstName: String?
    let lastName: String?
    let nameAcronym: String?
    let teamName: String?
    let teamColour: String?
    let headshotUrl: String?

    var id: Int { driverNumber }

    var displayName: String {
        let name = [firstName, lastName].compactMap { $0 }.joined(separator: " ")
        if !name.isEmpty { return name }
        return fullName ?? nameAcronym ?? "#\(driverNumber)"
    }

    var headshotImageURL: URL? {
        headshotUrl.flatMap { URL(string: $0) }
    }
}
