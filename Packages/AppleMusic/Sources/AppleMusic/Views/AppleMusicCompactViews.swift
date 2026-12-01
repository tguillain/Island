import SwiftUI

public struct AppleMusicCompactLeading: View {
    private let player: AppleMusicPlayer

    public init(player: AppleMusicPlayer) {
        self.player = player
    }

    public var body: some View {
        ArtworkView(image: player.artwork, size: 20)
    }
}

public struct AppleMusicCompactTrailing: View {
    private let player: AppleMusicPlayer

    public init(player: AppleMusicPlayer) {
        self.player = player
    }

    public var body: some View {
        EqualizerBars(player: player)
    }
}
