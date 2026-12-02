import SwiftUI

struct LevelHUDView: View {
    private static let barHeight: CGFloat = 5
    private static let barInset: CGFloat = 14

    let hud: LevelHUD
    let earWidth: CGFloat
    let notchWidth: CGFloat

    var body: some View {
        HStack(spacing: 0) {
            Image(systemName: hud.symbolName)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.white)
                .contentTransition(.symbolEffect(.replace))
                .frame(width: earWidth)
            Color.clear
                .frame(width: notchWidth)
            LevelBar(level: hud.displayedLevel)
                .frame(height: Self.barHeight)
                .padding(.leading, Self.barInset / 2)
                .padding(.trailing, Self.barInset)
                .frame(width: earWidth)
        }
        .frame(maxHeight: .infinity)
        .accessibilityElement()
        .accessibilityLabel(hud.kind == .volume ? "Volume" : "Brightness")
        .accessibilityValue(hud.isMuted ? "Muted" : "\(Int((hud.level * 100).rounded())) %")
    }
}

private struct LevelBar: View {
    let level: Double

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(.white.opacity(0.2))
                Capsule()
                    .fill(.white)
                    .frame(width: proxy.size.width * level)
            }
        }
        .animation(.spring(response: 0.25, dampingFraction: 0.9), value: level)
    }
}
