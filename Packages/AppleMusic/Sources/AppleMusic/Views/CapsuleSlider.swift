import SwiftUI

struct CapsuleSlider: View {
    let fraction: Double
    let tint: Color
    let onChange: (Double) -> Void
    let onCommit: (Double) -> Void

    @State private var dragFraction: Double?
    @State private var isHovered = false

    var body: some View {
        GeometryReader { proxy in
            let shown = dragFraction ?? fraction
            let isActive = isHovered || dragFraction != nil
            let barHeight: CGFloat = isActive ? 6 : 4
            ZStack(alignment: .leading) {
                Capsule().fill(MusicPalette.progressTrack)
                Capsule().fill(tint).frame(width: max(proxy.size.width * shown, barHeight))
                if isActive {
                    Circle()
                        .fill(.white)
                        .frame(width: 12, height: 12)
                        .offset(x: proxy.size.width * shown - 6)
                }
            }
            .frame(height: barHeight)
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
            .animation(.easeOut(duration: 0.15), value: isActive)
        }
        .frame(height: 14)
        .onHover { isHovered = $0 }
    }

    private static func clamp(_ value: Double) -> Double {
        min(max(value, 0), 1)
    }
}
