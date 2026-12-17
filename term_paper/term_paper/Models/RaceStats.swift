import Foundation

struct RaceStats: Identifiable {
    let weekend: RaceWeekend
    
    let result: SessionResult?

    var id: Int { weekend.id }
}
