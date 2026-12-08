import Foundation

struct SessionBoard: Sendable, Equatable {
    static let retention: TimeInterval = 6 * 60 * 60
    static let defaultAttentionMessage = "Claude needs your attention"
    static let finishedMessage = "Finished"

    private var sessionsByID: [String: ClaudeCodeSession] = [:]

    var sessions: [ClaudeCodeSession] {
        sessionsByID.values.sorted { $0.lastActivity > $1.lastActivity }
    }

    mutating func apply(_ event: HookEvent, hostBundleIdentifier: String? = nil, at date: Date) -> ClaudeCodeAlert? {
        pruneSessions(inactiveSince: date.addingTimeInterval(-Self.retention))
        guard let kind = event.kind else {
            return nil
        }
        guard kind != .sessionEnd else {
            sessionsByID[event.sessionID] = nil
            return nil
        }
        var session = sessionsByID[event.sessionID] ?? ClaudeCodeSession(
            id: event.sessionID,
            projectName: Self.projectName(from: event.workingDirectory),
            status: .idle,
            lastActivity: date,
            hostBundleIdentifier: nil
        )
        if event.workingDirectory != nil {
            session.projectName = Self.projectName(from: event.workingDirectory)
        }
        if let hostBundleIdentifier {
            session.hostBundleIdentifier = hostBundleIdentifier
        }
        let previousStatus = session.status
        guard kind != .notification || previousStatus.isActive else {
            return nil
        }
        session.status = Self.status(after: kind, event: event)
        session.lastActivity = date
        sessionsByID[event.sessionID] = session
        return Self.alert(for: session, previousStatus: previousStatus, event: event, kind: kind)
    }

    private mutating func pruneSessions(inactiveSince cutoff: Date) {
        sessionsByID = sessionsByID.filter { $0.value.lastActivity >= cutoff }
    }

    private static func status(after kind: HookEventKind, event: HookEvent) -> SessionStatus {
        switch kind {
        case .sessionStart, .sessionEnd:
            .idle
        case .userPromptSubmit, .postToolUse:
            .working(tool: nil)
        case .preToolUse:
            .working(tool: event.toolName)
        case .notification:
            .needsInput(message: event.message ?? defaultAttentionMessage)
        case .permissionRequest:
            .needsInput(message: "Permission needed: \(event.toolName ?? "tool")")
        case .stop:
            .finished
        }
    }

    private static func alert(
        for session: ClaudeCodeSession,
        previousStatus: SessionStatus,
        event: HookEvent,
        kind: HookEventKind
    ) -> ClaudeCodeAlert? {
        guard kind != .permissionRequest || SessionHost.answersPermissions(session.hostBundleIdentifier) else {
            return nil
        }
        return switch session.status {
        case .needsInput(let message):
            ClaudeCodeAlert(
                kind: .needsInput,
                projectName: session.projectName,
                message: message,
                hostBundleIdentifier: session.hostBundleIdentifier,
                sessionID: session.id
            )
        case .finished where previousStatus.isActive:
            ClaudeCodeAlert(
                kind: .finished,
                projectName: session.projectName,
                message: ReplySummary.make(from: event.lastAssistantMessage) ?? finishedMessage,
                hostBundleIdentifier: session.hostBundleIdentifier,
                sessionID: session.id
            )
        case .idle, .working, .finished:
            nil
        }
    }

    static func projectName(from workingDirectory: String?) -> String {
        guard let workingDirectory, !workingDirectory.isEmpty else {
            return "Claude Code"
        }
        return URL(fileURLWithPath: workingDirectory).lastPathComponent
    }
}
