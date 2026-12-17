import SwiftUI

struct AppHeaderView: View {
    let title: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            LogoMark()
            Text(title)
                .font(.largeTitle.bold())
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 8)
        .padding(.bottom, 4)
    }
}

private struct LogoMark: View {
    var body: some View {
        if UIImage(named: "f1-logo") != nil {
            Image("f1-logo")
                .resizable()
                .scaledToFit()
                .frame(height: 24)
        } else {
            Text("F1")
                .font(.system(size: 22, weight: .heavy, design: .rounded).italic())
                .foregroundStyle(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Theme.accent, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
        }
    }
}
