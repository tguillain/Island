import Foundation
import Testing
@testable import AppleMusic

struct PlayerInfoTests {
    @Test func parsesPlayingTrack() {
        let info = PlayerInfo(userInfo: [
            "Player State": "Playing",
            "Name": "Midnight drive",
            "Artist": "Neon coast",
            "Album": "Night lines",
            "Total Time": NSNumber(value: 204_000),
        ])

        #expect(info.state == .playing)
        #expect(info.track == Track(title: "Midnight drive", artist: "Neon coast", album: "Night lines", duration: 204))
    }

    @Test func keepsTrackWhenPaused() {
        let info = PlayerInfo(userInfo: ["Player State": "Paused", "Name": "Midnight drive"])

        #expect(info.state == .paused)
        #expect(info.track?.title == "Midnight drive")
        #expect(info.track?.duration == nil)
    }

    @Test func dropsTrackWhenStopped() {
        let info = PlayerInfo(userInfo: ["Player State": "Stopped", "Name": "Midnight drive"])

        #expect(info.state == .stopped)
        #expect(info.track == nil)
    }

    @Test func treatsUnknownStateAsStopped() {
        let info = PlayerInfo(userInfo: [:])

        #expect(info.state == .stopped)
        #expect(info.track == nil)
    }
}
