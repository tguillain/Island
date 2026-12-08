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
    }

    public let kind: Kind
    public let projectName: String
    public let message: String
    public let hostBundleIdentifier: String?
    public let sessionID: String?

    public init(kind: Kind, projectName: String, message: String, hostBundleIdentifier: String?, sessionID: String? = nil) {
        self.kind = kind
        self.projectName = projectName
        self.message = message
        self.hostBundleIdentifier = hostBundleIdentifier
        self.sessionID = sessionID
    }
}
