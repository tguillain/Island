import SwiftUI

public struct AppleMusicExpandedView: View {
    private let player: AppleMusicPlayer

    public init(player: AppleMusicPlayer) {
        self.player = player
    }

    public var body: some View {
        if let track = player.track, player.hasActivity {
            VStack(spacing: 10) {
                header(track)
                PlaybackProgressView(player: player, duration: track.duration)
                controls
            }
        } else {
            idle
        }
    }

    private func header(_ track: Track) -> some View {
        HStack(spacing: 14) {
            ArtworkView(image: player.artwork, size: 56)
            VStack(alignment: .leading, spacing: 2) {
                Text(track.title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(.white)
                Text(track.artist)
                    .font(.system(size: 13))
                    .foregroundStyle(MusicPalette.secondaryText)
            }
            .lineLimit(1)
            Spacer(minLength: 8)
            EqualizerBars(player: player)
        }
    }

    private var controls: some View {
        HStack(spacing: 32) {
            controlButton(symbol: "backward.fill", label: "Previous track", action: player.previousTrack)
            controlButton(symbol: player.isPlaying ? "pause.fill" : "play.fill", label: "Play or pause", action: player.togglePlayPause)
            controlButton(symbol: "forward.fill", label: "Next track", action: player.nextTrack)
        }
    }

    private func controlButton(symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 18))
                .foregroundStyle(.white)
                .frame(width: 32, height: 28)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    private var idle: some View {
        VStack(spacing: 8) {
            Image(systemName: "music.note")
                .font(.system(size: 22))
            Text("Nothing playing in Music")
                .font(.system(size: 13))
        }
        .foregroundStyle(MusicPalette.secondaryText)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
