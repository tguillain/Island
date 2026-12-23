import IslandUI
import SwiftUI

struct CapsuleSlider: View {
    private static let barHeight: CGFloat = 6

    let fraction: Double
    let onChange: (Double) -> Void
    let onCommit: (Double) -> Void

    @State private var dragFraction: Double?
    @State private var isHovered = false

    var body: some View {
        GeometryReader { proxy in
            let shown = dragFraction ?? fraction
            ZStack(alignment: .leading) {
                Capsule().fill(IslandTheme.progressTrack)
                Rectangle().fill(IslandTheme.primary).frame(width: proxy.size.width * shown)
            }
            .frame(height: Self.barHeight)
            .clipShape(Capsule())
            .overlay(alignment: .leading) {
                if isHovered || dragFraction != nil {
                    Circle()
                        .fill(IslandTheme.primary)
                        .frame(width: 12, height: 12)
                        .offset(x: proxy.size.width * shown - 6)
                }
            }
            .frame(maxHeight: .infinity)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let next = Self.clamp(value.location.x / max(proxy.size.width, 1))
                        dragFraction = next
                        onChange(next)
                    }
                    .onEnded { value in
                        let final = Self.clamp(value.location.x / max(proxy.size.width, 1))
                        dragFraction = nil
                        onCommit(final)
                    }
            )
        }
        .frame(height: 16)
        .onHover { isHovered = $0 }
    }

    private static func clamp(_ value: Double) -> Double {
        min(max(value, 0), 1)
    }
}
