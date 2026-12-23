import Foundation

/// A line of the Claude Code page: a session, or a workflow Kōbō runs.
enum ClaudeCodeEntry: Identifiable {
    case session(ClaudeCodeSession)
    case workflow(KoboWorkflowRun)

    var id: String {
        switch self {
        case .session(let session):
            "session:\(session.id)"
        case .workflow(let workflow):
            "workflow:\(workflow.id)"
        }
    }

    /// Waiting for the user first, then working, then what is over.
    var rank: Int {
        switch self {
        case .session(let session):
            switch session.status {
            case .needsInput: 0
            case .working: 1
            case .finished, .idle: 2
            }
        case .workflow(let workflow):
            switch workflow.status {
            case .needsYou: 0
            case .running: 1
            case .finished, .failed, .stopped: 2
            }
        }
    }

    var lastActivity: Date {
        switch self {
        case .session(let session):
            session.lastActivity
        case .workflow(let workflow):
            workflow.lastActivity
        }
    }

    static func ranked(sessions: [ClaudeCodeSession], workflows: [KoboWorkflowRun]) -> [ClaudeCodeEntry] {
        (sessions.map(ClaudeCodeEntry.session) + workflows.map(ClaudeCodeEntry.workflow)).sorted { lhs, rhs in
            lhs.rank == rhs.rank ? lhs.lastActivity > rhs.lastActivity : lhs.rank < rhs.rank
        }
    }
}
