import Foundation

public enum PlaybackState: Sendable, Equatable {
    case playing
    case paused
    case stopped

    init(rawState: String?) {
        switch rawState?.lowercased() {
        case "playing":
            self = .playing
        case "paused":
            self = .paused
        default:
            self = .stopped
        }
    }
}

public struct Track: Sendable, Equatable {
    public let title: String
    public let artist: String
    public let album: String
    public let duration: TimeInterval?

    public init(title: String, artist: String, album: String, duration: TimeInterval?) {
        self.title = title
        self.artist = artist
        self.album = album
        self.duration = duration
    }
}

struct PlayerInfo: Sendable, Equatable {
    let state: PlaybackState
    let track: Track?

    init(state: PlaybackState, track: Track?) {
        self.state = state
        self.track = track
    }

    init(userInfo: [AnyHashable: Any]) {
        let state = PlaybackState(rawState: userInfo["Player State"] as? String)
        guard state != .stopped, let title = userInfo["Name"] as? String else {
            self.init(state: state, track: nil)
            return
        }
        let totalTimeInMilliseconds = (userInfo["Total Time"] as? NSNumber)?.doubleValue
        let track = Track(
            title: title,
            artist: userInfo["Artist"] as? String ?? "",
            album: userInfo["Album"] as? String ?? "",
            duration: totalTimeInMilliseconds.map { $0 / 1000 }
        )
        self.init(state: state, track: track)
    }
}
