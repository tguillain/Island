import Testing
@testable import IslandUI

struct CompactActivityTests {
    @Test func attachesWhatWaitsForTheUserAndDetachesTheRest() {
        let arrangement = CompactArrangement([.music, .checksRunning, .claudeWaiting])

        #expect(arrangement.attached == .claudeWaiting)
        #expect(arrangement.trailing == .checksRunning)
        #expect(arrangement.leading == .music)
    }

    @Test func putsAReviewRequestBeforeWorkInProgress() {
        #expect(CompactArrangement([.claudeWorking, .reviewRequested]).attached == .reviewRequested)
    }

    @Test func showsNothingWithoutActivity() {
        let arrangement = CompactArrangement([])

        #expect(arrangement.attached == nil)
        #expect(!arrangement.hasDetached)
    }
}
