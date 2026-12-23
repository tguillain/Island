import IslandUI
import SwiftUI

public struct AppleMusicExpandedView<Accessory: View>: View {
    private let player: AppleMusicPlayer
    private let accessory: Accessory
    @State private var isArtworkEnlarged = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(player: AppleMusicPlayer, @ViewBuilder accessory: () -> Accessory) {
        self.player = player
        self.accessory = accessory()
    }

    public var body: some View {
        Group {
            if let track = player.track, player.hasActivity {
                VStack(spacing: 0) {
                    header(track)
                        .padding(.horizontal, IslandTheme.contentInset)
                    PlaybackProgressView(player: player, duration: track.duration)
                        .padding(.horizontal, IslandTheme.contentInset)
                        .padding(.top, 12)
                    PlaybackControls(player: player, accessory: accessory)
                        .padding(.horizontal, 9)
                        .padding(.top, 8)
                }
                .padding(.top, IslandTheme.contentGap)
                .padding(.bottom, 12)
            } else {
                IslandEmptyState(
                    title: "Nothing playing in Music",
                    message: "Start a song and it shows up here.",
                    buttonTitle: "Open Music",
                    action: player.openMusic
                )
            }
        }
        .onAppear(perform: player.refreshDetails)
        .onDisappear { isArtworkEnlarged = false }
    }

    private func header(_ track: Track) -> some View {
        HStack(spacing: 14) {
            artworkButton(track)
            VStack(alignment: .leading, spacing: 0) {
                Text(track.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(IslandTheme.primary)
                    .frame(height: 20)
                Text(track.artist)
                    .font(.system(size: 13))
                    .foregroundStyle(IslandTheme.secondary)
                    .frame(height: 18)
            }
            .lineLimit(1)
            .opacity(isArtworkEnlarged ? 0.6 : 1)
            Spacer(minLength: 0)
        }
    }

    private func artworkButton(_ track: Track) -> some View {
        let size = isArtworkEnlarged ? ArtworkMetrics.enlargedSize : ArtworkMetrics.size
        let radius = isArtworkEnlarged ? ArtworkMetrics.enlargedCornerRadius : ArtworkMetrics.cornerRadius
        return Button(action: player.revealInMusic) {
            ArtworkView(image: player.artwork, size: size, cornerRadius: radius)
                .overlay(alignment: .bottom) {
                    if isArtworkEnlarged {
                        artworkCaption(track)
                            .transition(.opacity)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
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
                .foregroundStyle(IslandTheme.primary)
                .lineLimit(2)
            Label("Open in Music", systemImage: "arrow.up.right")
                .labelStyle(.titleAndIcon)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(IslandTheme.body)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.black.opacity(0.62))
    }

    private func setArtworkEnlarged(_ isEnlarged: Bool) {
        guard isEnlarged != isArtworkEnlarged else {
            return
        }
        withAnimation(reduceMotion ? nil : .spring(response: 0.38, dampingFraction: 0.78)) {
            isArtworkEnlarged = isEnlarged
        }
    }
}
