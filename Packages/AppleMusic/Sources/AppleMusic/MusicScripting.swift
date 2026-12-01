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
    static let bundleIdentifier = "com.apple.Music"
    static let playerInfoNotification = Notification.Name("com.apple.Music.playerInfo")

    private static let snapshotScript = """
    tell application "Music"
        if player state is stopped then return {"stopped"}
        set currentTrack to current track
        return {player state as text, name of currentTrack, artist of currentTrack, album of currentTrack, duration of currentTrack, player position}
    end tell
    """

    var isMusicRunning: Bool {
        !NSRunningApplication.runningApplications(withBundleIdentifier: Self.bundleIdentifier).isEmpty
    }

    func send(_ command: MusicCommand) {
        run("tell application \"Music\" to \(command.rawValue)")
    }

    func playerPosition() -> TimeInterval? {
        run("tell application \"Music\" to player position")?.doubleValue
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
