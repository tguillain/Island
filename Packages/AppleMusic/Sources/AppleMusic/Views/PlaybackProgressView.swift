import SwiftUI

struct PlaybackProgressView: View {
    let player: AppleMusicPlayer
    let duration: TimeInterval?

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let position = player.position(at: context.date)
            HStack(spacing: 8) {
                Text(PlaybackTimestamp.format(position))
                progressBar(fraction: fraction(position))
                Text(duration.map(PlaybackTimestamp.format) ?? "--:--")
            }
            .font(.system(size: 11).monospacedDigit())
            .foregroundStyle(MusicPalette.secondaryText)
        }
    }

    private func fraction(_ position: TimeInterval) -> CGFloat {
        guard let duration, duration > 0 else {
            return 0
        }
        return CGFloat(min(max(position / duration, 0), 1))
    }

    private func progressBar(fraction: CGFloat) -> some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(MusicPalette.progressTrack)
                Capsule().fill(player.artworkAccentColor ?? .white).frame(width: proxy.size.width * fraction)
            }
        }
        .frame(height: 4)
        .animation(.easeInOut(duration: 0.6), value: player.artworkAccentColor)
    }
}
