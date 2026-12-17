import SwiftUI

struct StatusBadge: View {
    enum Style {
        case next
        case finished
    }

    let style: Style

    var body: some View {
        Text(title)
            .font(.caption2.weight(.bold))
            .foregroundStyle(style == .next ? Color.white : Theme.secondaryText)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(style == .next ? Theme.accent : Color.white.opacity(0.1), in: Capsule())
    }

    private var title: String {
        switch style {
        case .next: return "НАСТУПНА"
        case .finished: return "ЗАВЕРШЕНА"
        }
    }
}
