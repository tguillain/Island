import IslandUI
import SwiftUI

struct PlaybackProgressView: View {
    let player: AppleMusicPlayer
    let duration: TimeInterval?

    @State private var scrubPosition: TimeInterval?

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let position = scrubPosition ?? player.position(at: context.date)
            HStack(spacing: 10) {
                Text(PlaybackTimestamp.format(position))
                CapsuleSlider(fraction: fraction(position)) { fraction in
                    scrubPosition = duration.map { $0 * fraction }
                } onCommit: { fraction in
                    scrubPosition = nil
                    if let duration {
                        player.seek(to: duration * fraction)
                    }
                }
                .disabled(duration == nil)
                .accessibilityElement()
                .accessibilityLabel("Position")
                .accessibilityValue(PlaybackTimestamp.format(position))
                .accessibilityAdjustableAction { direction in
                    player.seek(to: position + (direction == .increment ? 10 : -10))
                }
                Text(duration.map { "-" + PlaybackTimestamp.format(max($0 - position, 0)) } ?? "--:--")
            }
            .font(.system(size: 11, weight: .medium).monospacedDigit())
            .foregroundStyle(IslandTheme.secondary)
            .frame(height: 16)
        }
    }

    private func fraction(_ position: TimeInterval) -> Double {
        guard let duration, duration > 0 else {
            return 0
        }
        return min(max(position / duration, 0), 1)
    }
}
