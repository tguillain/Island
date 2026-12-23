import IslandUI
import SwiftUI

/// Favorite at the left edge, output at the right edge, transport centred under the camera.
struct PlaybackControls<Accessory: View>: View {
    let player: AppleMusicPlayer
    let accessory: Accessory

    var body: some View {
        ZStack {
            HStack {
                favoriteButton
                Spacer()
                accessory
            }
            HStack(spacing: 0) {
                ModeToggle(symbol: "shuffle", label: "Shuffle", isOn: player.isShuffled, action: player.toggleShuffle)
                    .padding(.trailing, 30)
                HStack(spacing: 26) {
                    transportButton(symbol: "backward.fill", label: "Previous track", action: player.previousTrack)
                    transportButton(symbol: player.isPlaying ? "pause.fill" : "play.fill", label: player.isPlaying ? "Pause" : "Play", size: 23, action: player.togglePlayPause)
                    transportButton(symbol: "forward.fill", label: "Next track", action: player.nextTrack)
                }
                ModeToggle(symbol: repeatSymbol, label: repeatLabel, isOn: player.repeatMode != .off, action: player.cycleRepeatMode)
                    .padding(.leading, 30)
            }
        }
        .frame(height: 32)
    }

    private var favoriteButton: some View {
        let isFavorite = player.isFavorite == true
        return Button(action: player.toggleFavorite) {
            Image(systemName: isFavorite ? "star.fill" : "star")
                .font(.system(size: 16))
                .foregroundStyle(isFavorite ? IslandTheme.primary : IslandTheme.secondary)
                .frame(width: 32, height: 32)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(player.isFavorite == nil)
        .help(isFavorite ? "Remove from Favorites" : "Add to Favorites")
        .accessibilityLabel(isFavorite ? "Remove from Favorites" : "Add to Favorites")
    }

    private var repeatSymbol: String {
        player.repeatMode == .one ? "repeat.1" : "repeat"
    }

    private var repeatLabel: String {
        switch player.repeatMode {
        case .off:
            "Repeat: off"
        case .all:
            "Repeat: all"
        case .one:
            "Repeat: this song"
        }
    }

    private func transportButton(symbol: String, label: String, size: CGFloat = 17, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: size))
                .foregroundStyle(IslandTheme.primary)
                .frame(width: 32, height: 32)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

private struct ModeToggle: View {
    let symbol: String
    let label: String
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(isOn ? IslandTheme.primary : IslandTheme.secondary)
                .frame(width: 32, height: 32)
                .background(isOn ? IslandTheme.fill : .clear, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .help(label)
        .accessibilityLabel(label)
        .accessibilityValue(isOn ? "On" : "Off")
    }
}
