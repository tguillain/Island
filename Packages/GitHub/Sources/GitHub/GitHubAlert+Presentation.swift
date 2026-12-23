public extension GitHubAlert {
    var symbolName: String {
        switch kind {
        case .ciFailed:
            "xmark.circle"
        case .ciPassed:
            "checkmark"
        case .reviewRequested:
            "eye"
        }
    }

    var message: String {
        switch kind {
        case .ciFailed:
            "CI failed · \(pullRequestTitle)"
        case .ciPassed:
            "Checks passed · \(pullRequestTitle)"
        case .reviewRequested:
            "Review requested · \(pullRequestTitle)"
        }
    }
}
