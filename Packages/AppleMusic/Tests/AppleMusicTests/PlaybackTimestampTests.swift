import Testing
@testable import AppleMusic

struct PlaybackTimestampTests {
    @Test(arguments: [
        (0.0, "0:00"),
        (9.9, "0:09"),
        (72.0, "1:12"),
        (3_725.0, "62:05"),
        (-4.0, "0:00"),
    ])
    func formatsMinutesAndSeconds(interval: Double, expected: String) {
        #expect(PlaybackTimestamp.format(interval) == expected)
    }
}
