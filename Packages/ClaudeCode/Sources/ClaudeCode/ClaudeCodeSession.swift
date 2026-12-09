import Foundation

public enum SessionStatus: Sendable, Equatable {
    case idle
    case working(tool: String?)
    case needsInput(message: String)
    case finished

    var isActive: Bool {
        switch self {
        case .working, .needsInput:
            true
        case .idle, .finished:
            false
        }
    }

    var summary: String {
        switch self {
        case .idle:
            "Idle"
        case .working(let tool):
            tool.map { "Running \($0)" } ?? "Thinking"
        case .needsInput(let message):
            message
        case .finished:
            "Done"
        }
    }
}

public struct ClaudeCodeSession: Identifiable, Sendable, Equatable {
    public let id: String
    public internal(set) var projectName: String
    public internal(set) var status: SessionStatus
    public internal(set) var lastActivity: Date
    public internal(set) var hostBundleIdentifier: String?
}

public struct ClaudeCodeAlert: Sendable, Equatable {
    public enum Kind: Sendable, Equatable {
        case needsInput
        case finished
        case failed
    }

    /// Who the alert is about: a Claude Code session, or a workflow Kōbō runs.
    public enum Source: Sendable, Equatable {
        case claudeCode
        case koboWorkflow
    }

    public let kind: Kind
    public let projectName: String
    public let message: String
    public let hostBundleIdentifier: String?
    public let sessionID: String?
    /// Where a click goes when the alert has its own link, such as a Kōbō workflow.
    public let link: URL?
    public let source: Source

    public init(
        kind: Kind,
        projectName: String,
        message: String,
        hostBundleIdentifier: String?,
        sessionID: String? = nil,
        link: URL? = nil,
        source: Source = .claudeCode
    ) {
        self.kind = kind
        self.projectName = projectName
        self.message = message
        self.hostBundleIdentifier = hostBundleIdentifier
        self.sessionID = sessionID
        self.link = link
        self.source = source
    }
}
