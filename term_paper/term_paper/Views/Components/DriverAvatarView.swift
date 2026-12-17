import SwiftUI

struct DriverAvatarView: View {
    let url: URL?
    let size: CGFloat

    var body: some View {
        AsyncImage(url: url) { image in
            image.resizable().scaledToFill()
        } placeholder: {
            Image(systemName: "person.fill")
                .foregroundStyle(Theme.secondaryText)
        }
        .frame(width: size, height: size)
        .background(Color.white.opacity(0.08))
        .clipShape(Circle())
    }
}
