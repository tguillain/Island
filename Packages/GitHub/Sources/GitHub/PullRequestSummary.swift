import Foundation

public enum CIState: Sendable, Equatable {
    case passing
    case failing
    case running
    case none

    init(rollupState: String?) {
        switch rollupState {
        case "SUCCESS":
            self = .passing
        case "FAILURE", "ERROR":
            self = .failing
        case "PENDING", "EXPECTED":
            self = .running
        default:
            self = .none
        }
    }
}

public enum PullRequestRole: Sendable, Equatable {
    case authored
    case reviewRequested(author: String?)
}

public struct PullRequestSummary: Identifiable, Sendable, Equatable {
    public let number: Int
    public let title: String
    public let repository: String
    public let url: URL
    public let updatedAt: Date
    public let role: PullRequestRole
    public let ciState: CIState
    public let isApproved: Bool

    public init(
        number: Int,
        title: String,
        repository: String,
        url: URL,
        updatedAt: Date,
        role: PullRequestRole,
        ciState: CIState,
        isApproved: Bool
    ) {
        self.number = number
        self.title = title
        self.repository = repository
        self.url = url
        self.updatedAt = updatedAt
        self.role = role
        self.ciState = ciState
        self.isApproved = isApproved
    }

    public var id: String {
        switch role {
        case .authored:
            "authored:\(url.absoluteString)"
        case .reviewRequested:
            "review:\(url.absoluteString)"
        }
    }

    var priority: Int {
        switch (role, ciState) {
        case (.authored, .failing):
            0
        case (.reviewRequested, _):
            1
        case (.authored, .running):
            2
        case (.authored, _):
            3
        }
    }

    static func ranked(_ pullRequests: [PullRequestSummary]) -> [PullRequestSummary] {
        pullRequests.sorted { lhs, rhs in
            lhs.priority == rhs.priority ? lhs.updatedAt > rhs.updatedAt : lhs.priority < rhs.priority
        }
    }
}

public struct GitHubAlert: Sendable, Equatable {
    public enum Kind: Sendable, Equatable {
        case ciFailed
        case ciPassed
        case reviewRequested
    }

    public let kind: Kind
    public let repository: String
    public let pullRequestTitle: String
    public let url: URL

    public init(kind: Kind, repository: String, pullRequestTitle: String, url: URL) {
        self.kind = kind
        self.repository = repository
        self.pullRequestTitle = pullRequestTitle
        self.url = url
    }
}
