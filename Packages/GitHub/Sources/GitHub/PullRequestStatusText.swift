enum PullRequestStatusText {
    static func subtitle(for pullRequest: PullRequestSummary) -> String {
        [pullRequest.repository, status(for: pullRequest)].compactMap { $0 }.joined(separator: " · ")
    }

    private static func status(for pullRequest: PullRequestSummary) -> String? {
        switch (pullRequest.role, pullRequest.ciState) {
        case (.reviewRequested(let author), _):
            author.map { "Review requested by \($0)" } ?? "Review requested"
        case (.authored, .failing):
            "CI failed"
        case (.authored, .running):
            "CI running"
        case (.authored, .passing):
            pullRequest.isApproved ? "Approved, checks passed" : "Checks passed"
        case (.authored, .none):
            pullRequest.isApproved ? "Approved" : nil
        }
    }
}
