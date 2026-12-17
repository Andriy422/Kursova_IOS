import SwiftUI

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        let value = Scanner(string: cleaned).scanUInt64(representation: .hexadecimal) ?? 0x888888
        // Розбиття 24-бітне HEX-число на канали RGB за допомогою побітових зсувів та маскування
        self.init(
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255
        )
    }
}

extension Driver {
    var teamColor: Color { teamColour.map { Color(hex: $0) } ?? Theme.teamFallback  }
}
