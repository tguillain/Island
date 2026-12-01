import Testing
@testable import AppleMusic

struct PlaybackDetailsTests {
    @Test func parsesScriptValues() {
        let details = PlaybackDetails(values: ["72.5", "true", "false", "all"])

        #expect(details == PlaybackDetails(position: 72.5, isFavorite: true, isShuffled: false, repeatMode: .all))
    }

    @Test func acceptsCommaDecimalsFromFrenchLocale() {
        #expect(PlaybackDetails(values: ["12,25", "", "true", "one"]).position == 12.25)
    }

    @Test func leavesUnknownValuesEmpty() {
        let details = PlaybackDetails(values: ["", "", "maybe", "sometimes"])

        #expect(details == PlaybackDetails(position: nil, isFavorite: nil, isShuffled: nil, repeatMode: nil))
        #expect(PlaybackDetails(values: []).repeatMode == nil)
    }

    @Test func cyclesRepeatModes() {
        #expect(RepeatMode.off.next == .all)
        #expect(RepeatMode.all.next == .one)
        #expect(RepeatMode.one.next == .off)
    }
}
