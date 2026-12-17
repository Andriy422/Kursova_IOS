import SwiftUI

enum Theme {
    static let accent = Color(.themeAccent)
    static let background = Color(.themeBackground)
    static let card = Color(.themeCard)
    static let secondaryText = Color(.themeSecondaryText)

    static let primaryText = Color(.themePrimaryText)
    static let fill = Color(.themeFill)
    static let border = Color(.themeBorder)
    static let success = Color(.themeSuccess)
    static let danger = Color(.themeDanger)
    static let warning = Color(.themeWarning)
    static let gold = Color(.themeGold)
    static let silver = Color(.themeSilver)
    static let bronze = Color(.themeBronze)
    static let teamFallback = Color(.themeTeamFallback)

    static let cornerRadius: CGFloat = 14
    static let screenPadding: CGFloat = 16
}

extension View {
    func cardStyle(stripe: Color? = Theme.accent) -> some View {
        self
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous))
            .overlay(alignment: .leading) {
                if let stripe {
                    Capsule().fill(stripe).frame(width: 4).padding(.vertical, 14)
                }
            }
    }
}
