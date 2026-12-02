import Foundation
import Testing
@testable import GitHub

struct ActivityChangesTests {
    @Test func firstSnapshotIsSilent() {
        let current = [Fixtures.pullRequest(1, ci: .failing), Fixtures.pullRequest(2, role: .reviewRequested(author: nil))]

        #expect(ActivityChanges.alerts(previous: nil, current: current).isEmpty)
    }

    @Test func alertsWhenChecksFail() {
        let alerts = ActivityChanges.alerts(
            previous: [Fixtures.pullRequest(1, ci: .running)],
            current: [Fixtures.pullRequest(1, ci: .failing)]
        )

        #expect(alerts.map(\.kind) == [.ciFailed])
    }

    @Test func alertsWhenRunningChecksPass() {
        let alerts = ActivityChanges.alerts(
            previous: [Fixtures.pullRequest(1, ci: .running)],
            current: [Fixtures.pullRequest(1, ci: .passing)]
        )

        #expect(alerts.map(\.kind) == [.ciPassed])
    }

    @Test func staysQuietWhenStateIsUnchanged() {
        let alerts = ActivityChanges.alerts(
            previous: [Fixtures.pullRequest(1, ci: .failing), Fixtures.pullRequest(2, ci: .passing)],
            current: [Fixtures.pullRequest(1, ci: .failing), Fixtures.pullRequest(2, ci: .passing)]
        )

        #expect(alerts.isEmpty)
    }

    @Test func alertsOnlyForNewReviewRequests() {
        let existing = Fixtures.pullRequest(2, role: .reviewRequested(author: "camille"))
        let new = Fixtures.pullRequest(3, role: .reviewRequested(author: "alex"))

        let alerts = ActivityChanges.alerts(previous: [existing], current: [existing, new])

        #expect(alerts == [GitHubAlert(
            kind: .reviewRequested,
            repository: "repo",
            pullRequestTitle: "PR 3",
            url: URL(string: "https://github.com/acme/repo/pull/3")!
        )])
    }

    @Test func ranksFailuresThenReviewsThenRunningChecks() {
        let ranked = PullRequestSummary.ranked([
            Fixtures.pullRequest(1, ci: .passing, updatedAt: 50),
            Fixtures.pullRequest(2, ci: .running),
            Fixtures.pullRequest(3, role: .reviewRequested(author: nil)),
            Fixtures.pullRequest(4, ci: .failing),
        ])

        #expect(ranked.map(\.number) == [4, 3, 2, 1])
    }
}
