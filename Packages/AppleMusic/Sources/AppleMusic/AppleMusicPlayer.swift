import AppKit
import Observation

@MainActor
@Observable
public final class AppleMusicPlayer {
    public private(set) var state: PlaybackState = .stopped
    public private(set) var track: Track?
    public private(set) var artwork: NSImage?
    public private(set) var isFavorite: Bool?
    public private(set) var isShuffled = false
    public private(set) var repeatMode: RepeatMode = .off
    public private(set) var airPlayDevices: [AirPlayDevice] = []
    @ObservationIgnored public var findsMissingArtwork = true
    private(set) var artworkAccent: RGBColor?
    private var anchorPosition: TimeInterval = 0
    private var anchorDate = Date()
    @ObservationIgnored private var observer: NSObjectProtocol?
    @ObservationIgnored private let scripting = MusicScripting()
    @ObservationIgnored private let catalogLoader = CatalogArtworkLoader()
    @ObservationIgnored private var catalogArtworkCache: [String: NSImage] = [:]
    @ObservationIgnored private var artworkTask: Task<Void, Never>?
    @ObservationIgnored private var isPreview = false

    public init() {}

    public static func preview(
        track: Track,
        artwork: NSImage?,
        position: TimeInterval,
        isFavorite: Bool,
        isShuffled: Bool,
        repeatMode: RepeatMode
    ) -> AppleMusicPlayer {
        let player = AppleMusicPlayer()
        player.isPreview = true
        player.state = .playing
        player.track = track
        player.display(artwork)
        player.isFavorite = isFavorite
        player.isShuffled = isShuffled
        player.repeatMode = repeatMode
        player.anchor(at: position)
        return player
    }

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

    public func revealInMusic() {
        guard !isPreview, let track else {
            return
        }
        Task { [catalogLoader, scripting] in
            if let url = await catalogLoader.musicAppURL(artist: track.artist, title: track.title, album: track.album) {
                NSWorkspace.shared.open(url)
            } else {
                scripting.revealCurrentTrack()
            }
        }
    }

    func openMusic() {
        guard !isPreview,
              let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.apple.Music")
        else {
            return
        }
        NSWorkspace.shared.openApplication(at: url, configuration: NSWorkspace.OpenConfiguration())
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

    public func seek(to position: TimeInterval) {
        let clamped = min(max(position, 0), track?.duration ?? position)
        scripting.seek(to: clamped)
        anchor(at: clamped)
    }

    public func toggleFavorite() {
        let target = !(isFavorite ?? false)
        if scripting.setFavorite(target) {
            isFavorite = target
        }
    }

    public func toggleShuffle() {
        isShuffled.toggle()
        scripting.setShuffle(isShuffled)
    }

    public func cycleRepeatMode() {
        repeatMode = repeatMode.next
        scripting.setRepeat(repeatMode)
    }

    public var remoteAirPlayDevices: [AirPlayDevice] {
        airPlayDevices.filter { !$0.isComputer }
    }

    public var selectedRemoteAirPlayDevices: [AirPlayDevice] {
        remoteAirPlayDevices.filter(\.isSelected)
    }

    public func refreshAirPlayDevices() {
        guard !isPreview else {
            return
        }
        airPlayDevices = scripting.airPlayDevices()
    }

    public func toggleAirPlay(_ device: AirPlayDevice) {
        scripting.setAirPlayDevices(AirPlayDevice.selection(afterToggling: device, in: airPlayDevices))
        refreshAirPlayDevices()
    }

    public func playOnThisMac() {
        let computer = airPlayDevices.filter(\.isComputer).map(\.id)
        guard !selectedRemoteAirPlayDevices.isEmpty, !computer.isEmpty else {
            return
        }
        scripting.setAirPlayDevices(computer)
        refreshAirPlayDevices()
    }

    public func refreshDetails() {
        guard !isPreview, hasActivity, let details = scripting.details() else {
            return
        }
        apply(details)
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
        if let details = scripting.details() {
            apply(details)
        } else {
            anchor(at: scripting.playerPosition() ?? 0)
        }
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
            refreshDetails()
        }
    }

    private func apply(_ details: PlaybackDetails) {
        if let position = details.position {
            anchor(at: position)
        }
        isFavorite = details.isFavorite
        isShuffled = details.isShuffled ?? isShuffled
        repeatMode = details.repeatMode ?? repeatMode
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
            let data = await catalogLoader.artworkData(artist: track.artist, title: track.title, album: track.album)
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
