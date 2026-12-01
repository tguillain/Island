import Foundation
import Testing
@testable import ClaudeCode

struct ElapsedTimeLabelTests {
    @Test(arguments: [
        (30.0, "now"),
        (150.0, "2 min"),
        (7_300.0, "2 h"),
        (190_000.0, "2 d"),
    ])
    func formatsElapsedTime(seconds: Double, expected: String) {
        let start = Date(timeIntervalSinceReferenceDate: 0)

        #expect(ElapsedTimeLabel.text(since: start, now: start.addingTimeInterval(seconds)) == expected)
    }
}
