enum ActivityChanges {
    static func alerts(previous: [PullRequestSummary]?, current: [PullRequestSummary]) -> [GitHubAlert] {
        guard let previous else {
            return []
        }
        let previousByID = Dictionary(previous.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        return current.compactMap { pullRequest in
            alert(for: pullRequest, before: previousByID[pullRequest.id])
        }
    }

    private static func alert(for pullRequest: PullRequestSummary, before: PullRequestSummary?) -> GitHubAlert? {
        let kind: GitHubAlert.Kind?
        switch (pullRequest.role, before?.ciState, pullRequest.ciState) {
        case (.reviewRequested, nil, _):
            kind = .reviewRequested
        case (.authored, .some(let previousState), .failing) where previousState != .failing:
            kind = .ciFailed
        case (.authored, .running, .passing):
            kind = .ciPassed
        default:
            kind = nil
        }
        return kind.map { GitHubAlert(
                kind: $0,
                repository: pullRequest.repository,
                pullRequestTitle: pullRequest.title,
                url: pullRequest.url
            ) }
    }
}
