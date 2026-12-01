import SwiftUI

struct PlaybackProgressView: View {
    let player: AppleMusicPlayer
    let duration: TimeInterval?

    @State private var scrubPosition: TimeInterval?

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let position = scrubPosition ?? player.position(at: context.date)
            HStack(spacing: 8) {
                Text(PlaybackTimestamp.format(position))
                    .frame(width: 34, alignment: .trailing)
                CapsuleSlider(
                    fraction: fraction(position),
                    tint: player.artworkAccentColor ?? .white
                ) { fraction in
                    scrubPosition = duration.map { $0 * fraction }
                } onCommit: { fraction in
                    scrubPosition = nil
                    if let duration {
                        player.seek(to: duration * fraction)
                    }
                }
                .disabled(duration == nil)
                .animation(.easeInOut(duration: 0.6), value: player.artworkAccentColor)
                Text(duration.map { "-" + PlaybackTimestamp.format(max($0 - position, 0)) } ?? "--:--")
                    .frame(width: 40, alignment: .leading)
            }
            .font(.system(size: 11).monospacedDigit())
            .foregroundStyle(MusicPalette.secondaryText)
        }
    }

    private func fraction(_ position: TimeInterval) -> Double {
        guard let duration, duration > 0 else {
            return 0
        }
        return min(max(position / duration, 0), 1)
    }
}
