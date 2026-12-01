import AppKit
import Observation

@MainActor
@Observable
public final class AppleMusicPlayer {
    public private(set) var state: PlaybackState = .stopped
    public private(set) var track: Track?
    public private(set) var artwork: NSImage?
    @ObservationIgnored public var findsMissingArtwork = true
    private(set) var artworkAccent: RGBColor?
    private var anchorPosition: TimeInterval = 0
    private var anchorDate = Date()
    @ObservationIgnored private var observer: NSObjectProtocol?
    @ObservationIgnored private let scripting = MusicScripting()
    @ObservationIgnored private let catalogLoader = CatalogArtworkLoader()
    @ObservationIgnored private var catalogArtworkCache: [String: NSImage] = [:]
    @ObservationIgnored private var artworkTask: Task<Void, Never>?

    public init() {}

    public var isPlaying: Bool {
        state == .playing
    }

    public var hasActivity: Bool {
        state != .stopped && track != nil
    }

    public func start() {
        observer = DistributedNotificationCenter.default().addObserver(
            forName: MusicScripting.playerInfoNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            let info = PlayerInfo(userInfo: notification.userInfo ?? [:])
            MainActor.assumeIsolated { self?.apply(info) }
        }
        refresh()
    }

    public func stop() {
        if let observer {
            DistributedNotificationCenter.default().removeObserver(observer)
        }
        observer = nil
    }

    public func position(at date: Date) -> TimeInterval {
        guard isPlaying else {
            return anchorPosition
        }
        let elapsed = anchorPosition + date.timeIntervalSince(anchorDate)
        return min(elapsed, track?.duration ?? elapsed)
    }

    public func togglePlayPause() {
        scripting.send(.playPause)
    }

    public func nextTrack() {
        scripting.send(.nextTrack)
    }

    public func previousTrack() {
        scripting.send(.previousTrack)
    }

    private func apply(_ info: PlayerInfo) {
        let trackChanged = info.track != track
        state = info.state
        track = info.track
        guard info.state != .stopped, let track = info.track else {
            artworkTask?.cancel()
            display(nil)
            return
        }
        anchor(at: scripting.playerPosition() ?? 0)
        if trackChanged || artwork == nil {
            loadArtwork(for: track)
        }
    }

    private func refresh() {
        guard let snapshot = scripting.snapshot() else {
            return
        }
        state = snapshot.info.state
        track = snapshot.info.track
        anchor(at: snapshot.position)
        if let track = snapshot.info.track, hasActivity {
            loadArtwork(for: track)
        }
    }

    private func loadArtwork(for track: Track) {
        artworkTask?.cancel()
        if let localArtwork = scripting.currentArtwork() {
            display(localArtwork)
            return
        }
        let cacheKey = Self.catalogCacheKey(for: track)
        display(catalogArtworkCache[cacheKey])
        guard artwork == nil, findsMissingArtwork else {
            return
        }
        artworkTask = Task { [weak self, catalogLoader] in
            let data = await catalogLoader.artworkData(artist: track.artist, album: track.album)
            guard !Task.isCancelled, let data, let image = NSImage(data: data) else {
                return
            }
            self?.storeCatalogArtwork(image, for: track, cacheKey: cacheKey)
        }
    }

    private func storeCatalogArtwork(_ image: NSImage, for track: Track, cacheKey: String) {
        catalogArtworkCache[cacheKey] = image
        guard self.track == track else {
            return
        }
        display(image)
    }

    private func display(_ image: NSImage?) {
        artwork = image
        artworkAccent = image.map(ArtworkAccent.accent(of:))
    }

    private static func catalogCacheKey(for track: Track) -> String {
        "\(track.artist.lowercased())|\(track.album.lowercased())"
    }

    private func anchor(at position: TimeInterval) {
        anchorPosition = position
        anchorDate = Date()
    }
}
