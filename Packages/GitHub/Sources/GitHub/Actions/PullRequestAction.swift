public enum PullRequestAction: Sendable, Equatable {
    case approve
    case rerunFailedChecks
    case merge

    public var title: String {
        switch self {
        case .approve:
            "Approve"
        case .rerunFailedChecks:
            "Re-run"
        case .merge:
            "Merge"
        }
    }

    public var needsConfirmation: Bool {
        self == .merge
    }
}

public enum PullRequestActionState: Sendable, Equatable {
    case running
    case succeeded
    case failed(String)
}

public extension PullRequestSummary {
    var availableAction: PullRequestAction? {
        switch (role, ciState) {
        case (.reviewRequested, _):
            .approve
        case (.authored, .failing):
            .rerunFailedChecks
        case (.authored, .passing), (.authored, .none):
            isApproved ? .merge : nil
        case (.authored, .running):
            nil
        }
    }
}

extension PullRequestSummary {
    var repositoryPath: String? {
        let components = url.pathComponents.filter { $0 != "/" }
        guard components.count >= 2 else {
            return nil
        }
        return "\(components[0])/\(components[1])"
    }
}
