import Testing
@testable import GitHub

struct PullRequestStatusTextTests {
    @Test func describesAuthoredChecks() {
        #expect(PullRequestStatusText.subtitle(for: Fixtures.pullRequest(1, ci: .failing)) == "repo · CI failed")
        #expect(PullRequestStatusText.subtitle(for: Fixtures.pullRequest(1, ci: .running)) == "repo · CI running")
        #expect(PullRequestStatusText.subtitle(for: Fixtures.pullRequest(1, ci: .none)) == "repo")
    }

    @Test func namesReviewRequester() {
        let request = Fixtures.pullRequest(2, role: .reviewRequested(author: "camille"))

        #expect(PullRequestStatusText.subtitle(for: request) == "repo · Review requested by camille")
    }
}
