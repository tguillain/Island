import IslandUI
import SwiftUI

struct LevelHUDView: View {
    private static let inset: CGFloat = 14
    private static let barSize = CGSize(width: 72, height: 6)

    let hud: LevelHUD
    let sideWidth: CGFloat
    let notchSize: CGSize

    var body: some View {
        HStack(spacing: 0) {
            Image(systemName: hud.symbolName)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(IslandTheme.primary)
                .contentTransition(.symbolEffect(.replace))
                .padding(.leading, Self.inset)
                .frame(width: sideWidth, alignment: .leading)
            Color.clear
                .frame(width: notchSize.width)
            LevelBar(level: hud.displayedLevel)
                .frame(width: Self.barSize.width, height: Self.barSize.height)
                .padding(.trailing, Self.inset)
                .frame(width: sideWidth, alignment: .trailing)
        }
        .frame(height: notchSize.height)
        .accessibilityElement()
        .accessibilityLabel(hud.kind == .volume ? "Volume" : "Brightness")
        .accessibilityValue(hud.isMuted ? "Muted" : "\(Int((hud.level * 100).rounded())) %")
    }
}

struct LevelBar: View {
    let level: Double

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(IslandTheme.meterTrack)
                Rectangle()
                    .fill(IslandTheme.primary)
                    .frame(width: proxy.size.width * level)
            }
            .clipShape(Capsule())
        }
        .animation(reduceMotion ? nil : .spring(response: 0.25, dampingFraction: 0.9), value: level)
    }
}
