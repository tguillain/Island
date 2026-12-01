import SwiftUI

struct PlaybackControls<Accessory: View>: View {
    private static var sideWidth: CGFloat { 72 }

    let player: AppleMusicPlayer
    let accessory: Accessory

    var body: some View {
        HStack(spacing: 0) {
            HStack(spacing: 4) {
                ModeToggle(symbol: "shuffle", label: "Shuffle", isOn: player.isShuffled, tint: tint, action: player.toggleShuffle)
                ModeToggle(symbol: repeatSymbol, label: repeatLabel, isOn: player.repeatMode != .off, tint: tint, action: player.cycleRepeatMode)
            }
            .frame(width: Self.sideWidth, alignment: .leading)
            Spacer(minLength: 0)
            HStack(spacing: 22) {
                transportButton(symbol: "backward.fill", label: "Previous track", action: player.previousTrack)
                transportButton(symbol: player.isPlaying ? "pause.fill" : "play.fill", label: "Play or pause", size: 22, action: player.togglePlayPause)
                transportButton(symbol: "forward.fill", label: "Next track", action: player.nextTrack)
            }
            Spacer(minLength: 0)
            accessory
                .frame(width: Self.sideWidth, alignment: .trailing)
        }
    }

    private var tint: Color {
        player.artworkAccentColor ?? .white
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

    private func transportButton(symbol: String, label: String, size: CGFloat = 16, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: size))
                .foregroundStyle(.white)
                .frame(width: 30, height: 28)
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
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(isOn ? tint : .white.opacity(0.4))
                .frame(width: 26, height: 24)
                .background(.white.opacity(isOn ? 0.12 : 0), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(label)
        .accessibilityLabel(label)
        .accessibilityValue(isOn ? "On" : "Off")
    }
}
