import SwiftUI

public struct AppleMusicExpandedView<Accessory: View>: View {
    private let player: AppleMusicPlayer
    private let onArtworkEnlargedChange: (Bool) -> Void
    private let accessory: Accessory
    @State private var isArtworkEnlarged = false

    public init(
        player: AppleMusicPlayer,
        onArtworkEnlargedChange: @escaping (Bool) -> Void = { _ in },
        @ViewBuilder accessory: () -> Accessory
    ) {
        self.player = player
        self.onArtworkEnlargedChange = onArtworkEnlargedChange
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
        .onDisappear { setArtworkEnlarged(false) }
    }

    private func header(_ track: Track) -> some View {
        HStack(spacing: 14) {
            artworkButton(track)
            VStack(alignment: .leading, spacing: 2) {
                Text(track.title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(.white)
                Text(track.artist)
                    .font(.system(size: 13))
                    .foregroundStyle(MusicPalette.secondaryText)
            }
            .lineLimit(1)
            .opacity(isArtworkEnlarged ? 0.55 : 1)
            Spacer(minLength: 8)
            favoriteButton
        }
    }

    private func artworkButton(_ track: Track) -> some View {
        Button(action: player.revealInMusic) {
            ArtworkView(image: player.artwork, size: isArtworkEnlarged ? ArtworkMetrics.enlargedSize : ArtworkMetrics.size)
                .overlay(alignment: .bottom) {
                    if isArtworkEnlarged {
                        artworkCaption(track)
                            .transition(.opacity)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: (isArtworkEnlarged ? ArtworkMetrics.enlargedSize : ArtworkMetrics.size) * 0.22, style: .continuous))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover(perform: setArtworkEnlarged)
        .help("Open in Music")
        .accessibilityLabel("Open \(track.album) in Music")
    }

    private func artworkCaption(_ track: Track) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(track.album)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.white)
                .lineLimit(2)
            Text(track.artist)
                .font(.system(size: 10))
                .foregroundStyle(.white.opacity(0.75))
                .lineLimit(1)
            Label("Open in Music", systemImage: "arrow.up.right")
                .labelStyle(.titleAndIcon)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(player.artworkAccentColor ?? .white)
                .padding(.top, 3)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(.black.opacity(0.62))
    }

    private func setArtworkEnlarged(_ isEnlarged: Bool) {
        guard isEnlarged != isArtworkEnlarged else {
            return
        }
        withAnimation(.spring(response: 0.38, dampingFraction: 0.78)) {
            isArtworkEnlarged = isEnlarged
        }
        onArtworkEnlargedChange(isEnlarged)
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
