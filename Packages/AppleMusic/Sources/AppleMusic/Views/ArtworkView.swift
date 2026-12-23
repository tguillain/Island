import IslandUI
import SwiftUI

public struct ArtworkView: View {
    private static let placeholder = Color(red: 0.85, green: 0.35, blue: 0.19)

    private let image: NSImage?
    private let size: CGFloat
    private let cornerRadius: CGFloat

    public init(image: NSImage?, size: CGFloat, cornerRadius: CGFloat) {
        self.image = image
        self.size = size
        self.cornerRadius = cornerRadius
    }

    public var body: some View {
        artwork
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }

    @ViewBuilder
    private var artwork: some View {
        if let image {
            Image(nsImage: image)
                .resizable()
                .aspectRatio(contentMode: .fill)
        } else {
            ZStack {
                Self.placeholder
                Image(systemName: "music.note")
                    .font(.system(size: size * 0.45, weight: .medium))
                    .foregroundStyle(.white)
            }
        }
    }
}
