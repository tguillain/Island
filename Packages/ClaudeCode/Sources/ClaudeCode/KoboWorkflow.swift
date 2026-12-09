import Foundation

/// A workflow Kōbō runs for a project, as Kōbō reports it step by step.
public struct KoboWorkflowRun: Identifiable, Sendable, Equatable {
    public enum Status: String, Sendable, Decodable {
        case running
        case needsYou = "needs_you"
        case finished
        case failed
        case stopped

        var isActive: Bool {
            self == .running || self == .needsYou
        }
    }

    public let id: String
    public internal(set) var workflowName: String
    public internal(set) var projectName: String
    public internal(set) var repositoryPath: String
    public internal(set) var status: Status
    public internal(set) var step: String?
    public internal(set) var stepIndex: Int?
    public internal(set) var stepCount: Int?
    public internal(set) var message: String?
    /// The Claude Code session the workflow's Claude steps run in.
    public internal(set) var sessionID: String?
    public internal(set) var lastActivity: Date

    /// Opens the project's workflow in Kōbō.
    public var url: URL? {
        var components = URLComponents()
        components.scheme = "kobo"
        components.host = "workflow"
        components.queryItems = [URLQueryItem(name: "path", value: repositoryPath)]
        return components.url
    }

    var summary: String {
        switch status {
        case .running:
            guard let step else {
                return "Starting"
            }
            if let stepIndex, let stepCount {
                return "Step \(stepIndex) of \(stepCount) · \(step)"
            }
            return step
        case .needsYou:
            return "Waiting for you · \(step ?? "validation")"
        case .finished:
            return "Finished"
        case .failed:
            return message ?? "Failed"
        case .stopped:
            return "Stopped"
        }
    }
}

/// What Kōbō posts to `/kobo/workflow` each time a run moves on.
struct KoboWorkflowEvent: Decodable, Sendable, Equatable {
    let runID: String
    let workflowName: String
    let projectName: String
    let repositoryPath: String
    let status: KoboWorkflowRun.Status
    let step: String?
    let stepIndex: Int?
    let stepCount: Int?
    let message: String?
    let sessionID: String?

    private enum CodingKeys: String, CodingKey {
        case runID = "run_id"
        case workflowName = "workflow"
        case projectName = "project"
        case repositoryPath = "repository_path"
        case status
        case step
        case stepIndex = "step_index"
        case stepCount = "step_count"
        case message
        case sessionID = "session_id"
    }
}

/// The runs Kōbō reported: kept while they run, and for a while once they end.
struct KoboWorkflowBoard: Sendable, Equatable {
    static let activeRetention: TimeInterval = 6 * 60 * 60
    static let endedRetention: TimeInterval = 30 * 60
    static let koboBundleIdentifier = "com.tguillain.kobo"

    private var runsByID: [String: KoboWorkflowRun] = [:]

    var runs: [KoboWorkflowRun] {
        runsByID.values.sorted { $0.lastActivity > $1.lastActivity }
    }

    mutating func apply(_ event: KoboWorkflowEvent, at date: Date) -> ClaudeCodeAlert? {
        prune(at: date)
        let previous = runsByID[event.runID]?.status
        let run = KoboWorkflowRun(
            id: event.runID,
            workflowName: event.workflowName,
            projectName: event.projectName,
            repositoryPath: event.repositoryPath,
            status: event.status,
            step: event.step,
            stepIndex: event.stepIndex,
            stepCount: event.stepCount,
            message: event.message,
            sessionID: event.sessionID,
            lastActivity: date
        )
        runsByID[event.runID] = run
        guard previous != event.status else {
            return nil
        }
        let kind: ClaudeCodeAlert.Kind
        let message: String
        switch event.status {
        case .finished:
            kind = .finished
            message = "\(event.workflowName) finished"
        case .failed:
            kind = .failed
            message = event.message ?? "\(event.workflowName) failed"
        case .running, .needsYou, .stopped:
            // Waiting for the user already alerts through the session's permission request.
            return nil
        }
        return ClaudeCodeAlert(
            kind: kind,
            projectName: event.projectName,
            message: message,
            hostBundleIdentifier: Self.koboBundleIdentifier,
            link: run.url,
            source: .koboWorkflow
        )
    }

    private mutating func prune(at date: Date) {
        runsByID = runsByID.filter { _, run in
            let age = date.timeIntervalSince(run.lastActivity)
            return age < (run.status.isActive ? Self.activeRetention : Self.endedRetention)
        }
    }
}
