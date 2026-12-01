import Foundation
import Testing
@testable import GitHub

struct ActivityMapperTests {
    @Test func mapsAuthoredPullRequestWithChecks() throws {
        let pullRequests = try ActivityMapper.pullRequests(from: Fixtures.response(authoredState: "FAILURE"))

        let authored = try #require(pullRequests.first)
        #expect(pullRequests.count == 1)
        #expect(authored.repository == "dailybiz-api")
        #expect(authored.ciState == .failing)
        #expect(authored.isApproved)
        #expect(authored.role == .authored)
    }

    @Test func mapsReviewRequestsAndSkipsNonPullRequestNodes() throws {
        let pullRequests = try ActivityMapper.pullRequests(from: Fixtures.response(authoredState: nil, reviewRequests: 2))

        #expect(pullRequests.count == 3)
        #expect(pullRequests.first?.ciState == CIState.none)
        #expect(pullRequests.last?.role == .reviewRequested(author: "camille"))
    }

    @Test(arguments: [
        ("SUCCESS", CIState.passing),
        ("ERROR", .failing),
        ("PENDING", .running),
        ("EXPECTED", .running),
        ("SOMETHING_NEW", .none),
    ])
    func mapsRollupStates(raw: String, expected: CIState) {
        #expect(CIState(rollupState: raw) == expected)
    }

    @Test func surfacesGraphQLErrors() {
        let data = Data(#"{"errors":[{"message":"Bad credentials"}]}"#.utf8)

        #expect(throws: ActivityMapperError.graphQL("Bad credentials")) {
            try ActivityMapper.pullRequests(from: data)
        }
    }
}
