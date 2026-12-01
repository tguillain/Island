import SwiftUI

public struct AppleMusicExpandedView<Accessory: View>: View {
    private let player: AppleMusicPlayer
    private let accessory: Accessory

    public init(player: AppleMusicPlayer, @ViewBuilder accessory: () -> Accessory) {
        self.player = player
        self.accessory = accessory()
    }

    public var body: some View {
        Group {
            if let track = player.track, player.hasActivity {
                VStack(spacing: 8) {
                    header(track)
                    PlaybackProgressView(player: player, duration: track.duration)
                    PlaybackControls(player: player, accessory: accessory)
                }
            } else {
                idle
            }
        }
        .onAppear(perform: player.refreshDetails)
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
            favoriteButton
        }
    }

    private var favoriteButton: some View {
        let isFavorite = player.isFavorite == true
        return Button(action: player.toggleFavorite) {
            Image(systemName: isFavorite ? "star.fill" : "star")
                .font(.system(size: 17))
                .foregroundStyle(isFavorite ? (player.artworkAccentColor ?? .white) : .white.opacity(0.5))
                .symbolEffect(.bounce, value: isFavorite)
                .frame(width: 30, height: 30)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(player.isFavorite == nil)
        .help(isFavorite ? "Remove from Favorites" : "Add to Favorites")
        .accessibilityLabel(isFavorite ? "Remove from Favorites" : "Add to Favorites")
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

public extension AppleMusicExpandedView where Accessory == EmptyView {
    init(player: AppleMusicPlayer) {
        self.init(player: player) { EmptyView() }
    }
}
