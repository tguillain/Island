import AppKit

struct MusicSnapshot: Sendable {
    let info: PlayerInfo
    let position: TimeInterval
}

enum MusicCommand: String {
    case playPause = "playpause"
    case nextTrack = "next track"
    case previousTrack = "previous track"
}

@MainActor
struct MusicScripting {
    private static let revealScript = """
    tell application "Music"
        try
            reveal current track
        end try
        activate
    end tell
    """

    static let bundleIdentifier = "com.apple.Music"
    static let playerInfoNotification = Notification.Name("com.apple.Music.playerInfo")

    private static let snapshotScript = """
    tell application "Music"
        if player state is stopped then return {"stopped"}
        set currentTrack to current track
        return {player state as text, name of currentTrack, artist of currentTrack, album of currentTrack, duration of currentTrack, player position}
    end tell
    """

    private static let detailsScript = """
    tell application "Music"
        set positionText to ""
        try
            set positionText to (player position as text)
        end try
        set favoriteText to ""
        try
            set favoriteText to (favorited of current track as text)
        end try
        return {positionText, favoriteText, (shuffle enabled as text), (song repeat as text)}
    end tell
    """

    private static let airPlayDevicesScript = """
    tell application "Music"
        set devices to {}
        repeat with device in AirPlay devices
            set end of devices to {persistent ID of device, name of device, (kind of device as text), (available of device as text), (selected of device as text)}
        end repeat
        return devices
    end tell
    """

    var isMusicRunning: Bool {
        !NSRunningApplication.runningApplications(withBundleIdentifier: Self.bundleIdentifier).isEmpty
    }

    func send(_ command: MusicCommand) {
        run("tell application \"Music\" to \(command.rawValue)")
    }

    func revealCurrentTrack() {
        run(Self.revealScript)
    }

    func playerPosition() -> TimeInterval? {
        run("tell application \"Music\" to player position")?.doubleValue
    }

    func details() -> PlaybackDetails? {
        guard let list = run(Self.detailsScript), list.numberOfItems > 0 else {
            return nil
        }
        return PlaybackDetails(values: (1...list.numberOfItems).map { list.atIndex($0)?.stringValue })
    }

    func seek(to position: TimeInterval) {
        run("tell application \"Music\" to set player position to \(String(format: "%.2f", max(position, 0)))")
    }

    @discardableResult
    func setFavorite(_ isFavorite: Bool) -> Bool {
        run("tell application \"Music\" to set favorited of current track to \(isFavorite)") != nil
    }

    func airPlayDevices() -> [AirPlayDevice] {
        guard let list = run(Self.airPlayDevicesScript), list.numberOfItems > 0 else {
            return []
        }
        return (1...list.numberOfItems).compactMap { index in
            guard let entry = list.atIndex(index), entry.numberOfItems > 0 else {
                return nil
            }
            return AirPlayDevice(values: (1...entry.numberOfItems).map { entry.atIndex($0)?.stringValue })
        }
    }

    func setAirPlayDevices(_ ids: [String]) {
        let safeIDs = ids.filter { $0.allSatisfy(\.isHexDigit) }
        guard !safeIDs.isEmpty else {
            return
        }
        let idList = safeIDs.map { "\"\($0)\"" }.joined(separator: ", ")
        run("""
        tell application "Music"
            set chosen to {}
            repeat with device in AirPlay devices
                if {persistent ID of device} is in {\(idList)} then set end of chosen to contents of device
            end repeat
            if chosen is not {} then set current AirPlay devices to chosen
        end tell
        """)
    }

    func setShuffle(_ isShuffled: Bool) {
        run("tell application \"Music\" to set shuffle enabled to \(isShuffled)")
    }

    func setRepeat(_ mode: RepeatMode) {
        run("tell application \"Music\" to set song repeat to \(mode.rawValue)")
    }

    func currentArtwork() -> NSImage? {
        guard let data = run("tell application \"Music\" to get raw data of artwork 1 of current track")?.data else {
            return nil
        }
        return NSImage(data: data)
    }

    func snapshot() -> MusicSnapshot? {
        guard let list = run(Self.snapshotScript), list.numberOfItems > 0 else {
            return nil
        }
        let state = PlaybackState(rawState: list.atIndex(1)?.stringValue)
        guard state != .stopped, list.numberOfItems >= 6 else {
            return MusicSnapshot(info: PlayerInfo(state: .stopped, track: nil), position: 0)
        }
        let track = Track(
            title: list.atIndex(2)?.stringValue ?? "",
            artist: list.atIndex(3)?.stringValue ?? "",
            album: list.atIndex(4)?.stringValue ?? "",
            duration: list.atIndex(5)?.doubleValue
        )
        return MusicSnapshot(info: PlayerInfo(state: state, track: track), position: list.atIndex(6)?.doubleValue ?? 0)
    }

    @discardableResult
    private func run(_ source: String) -> NSAppleEventDescriptor? {
        guard isMusicRunning, let script = NSAppleScript(source: source) else {
            return nil
        }
        var error: NSDictionary?
        let result = script.executeAndReturnError(&error)
        return error == nil ? result : nil
    }
}
