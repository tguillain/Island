import Foundation
@testable import GitHub

enum Fixtures {
    static func response(authoredState: String?, reviewRequests: Int = 0) -> Data {
        let rollup = authoredState.map { #"{"state":"\#($0)"}"# } ?? "null"
        let requests = (0..<reviewRequests).map { index in
            #"{"number":\#(100 + index),"title":"Fix login redirect","url":"https://github.com/acme/front-portal/pull/\#(100 + index)","updatedAt":"2026-12-01T10:00:00Z","repository":{"name":"front-portal"},"author":{"login":"camille"}}"#
        }
        let searchNodes = (requests + ["{}"]).joined(separator: ",")
        let json = #"""
        {"data":{"viewer":{"pullRequests":{"nodes":[
          {"number":42,"title":"Add invoice export","url":"https://github.com/acme/dailybiz-api/pull/42","updatedAt":"2026-12-01T09:00:00Z","reviewDecision":"APPROVED","repository":{"name":"dailybiz-api"},"commits":{"nodes":[{"commit":{"statusCheckRollup":\#(rollup)}}]}}
        ]}},"search":{"nodes":[\#(searchNodes)]}}}
        """#
        return Data(json.utf8)
    }

    static func pullRequest(
        _ number: Int,
        role: PullRequestRole = .authored,
        ci: CIState = .none,
        approved: Bool = false,
        updatedAt: TimeInterval = 0
    ) -> PullRequestSummary {
        PullRequestSummary(
            number: number,
            title: "PR \(number)",
            repository: "repo",
            url: URL(string: "https://github.com/acme/repo/pull/\(number)")!,
            updatedAt: Date(timeIntervalSinceReferenceDate: updatedAt),
            role: role,
            ciState: ci,
            isApproved: approved
        )
    }
}
