import IslandUI
import SwiftUI

/// Five bars in the artwork's colour. They rest while paused and hold still with Reduce Motion.
public struct EqualizerBars: View {
    private static let restingHeights: [CGFloat] = [3, 3, 3, 3, 3]
    private static let stillHeights: [CGFloat] = [7, 13, 16, 10, 6]
    private static let minimumHeight: CGFloat = 5
    private static let maximumHeight: CGFloat = 16

    private let player: AppleMusicPlayer
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(player: AppleMusicPlayer) {
        self.player = player
    }

    public var body: some View {
        let isAnimating = player.isPlaying && !reduceMotion
        TimelineView(.animation(minimumInterval: 1 / 30, paused: !isAnimating)) { context in
            let time = context.date.timeIntervalSinceReferenceDate
            HStack(spacing: 2) {
                ForEach(0..<Self.stillHeights.count, id: \.self) { index in
                    Capsule()
                        .fill(player.artworkAccentColor ?? IslandTheme.primary)
                        .frame(width: 2.5, height: height(index: index, time: time))
                }
            }
            .frame(height: Self.maximumHeight)
        }
        .accessibilityElement()
        .accessibilityLabel(player.isPlaying ? "Playing" : "Paused")
    }

    private func height(index: Int, time: TimeInterval) -> CGFloat {
        guard player.isPlaying else {
            return Self.restingHeights[index]
        }
        guard !reduceMotion else {
            return Self.stillHeights[index]
        }
        let wave = abs(sin(time * 2.85 + Double(index) * 1.3))
        return Self.minimumHeight + (Self.maximumHeight - Self.minimumHeight) * wave
    }
}
