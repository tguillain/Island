import SwiftUI

struct EqualizerBars: View {
    private static let barCount = 4
    private static let restingHeight: CGFloat = 3
    private static let maximumHeight: CGFloat = 14

    let isAnimating: Bool
    let color: Color

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: !isAnimating)) { context in
            let time = context.date.timeIntervalSinceReferenceDate
            HStack(spacing: 2) {
                ForEach(0..<Self.barCount, id: \.self) { index in
                    Capsule()
                        .fill(color)
                        .frame(width: 3, height: barHeight(index: index, time: time))
                }
            }
            .frame(height: Self.maximumHeight)
        }
        .animation(.easeInOut(duration: 0.6), value: color)
    }

    private func barHeight(index: Int, time: TimeInterval) -> CGFloat {
        guard isAnimating else {
            return Self.restingHeight
        }
        let wave = abs(sin(time * 4 + Double(index) * 1.3))
        return Self.restingHeight + (Self.maximumHeight - Self.restingHeight) * wave
    }
}

extension EqualizerBars {
    init(player: AppleMusicPlayer) {
        self.init(isAnimating: player.isPlaying, color: player.artworkAccentColor ?? MusicPalette.equalizer)
    }
}
