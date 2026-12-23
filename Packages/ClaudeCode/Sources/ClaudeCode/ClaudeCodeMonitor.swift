import AppKit
import Observation

public enum ClaudeCodeHeadline: Sendable, Equatable {
    case needsInput
    case working
}

@MainActor
@Observable
public final class ClaudeCodeMonitor {
    public private(set) var sessions: [ClaudeCodeSession] = []
    /// The workflows Kōbō runs, newest first.
    public private(set) var workflows: [KoboWorkflowRun] = []
    public private(set) var pendingPermissions: [PermissionPrompt] = []
    @ObservationIgnored public var onAlert: (@MainActor (ClaudeCodeAlert) -> Void)?
    @ObservationIgnored public var answersPermissions = true
    @ObservationIgnored public var permissionTimeout: Duration = .seconds(60)
    @ObservationIgnored private let permissionQueue = PermissionQueue()
    @ObservationIgnored private var board = SessionBoard()
    @ObservationIgnored private var workflowBoard = KoboWorkflowBoard()
    @ObservationIgnored private let decoder = JSONDecoder()

    public init() {
        permissionQueue.onChange = { [weak self] prompts in
            self?.pendingPermissions = prompts
        }
    }

    public var headline: ClaudeCodeHeadline? {
        if !pendingPermissions.isEmpty || workflows.contains(where: { $0.status == .needsYou }) {
            return .needsInput
        }
        if sessions.contains(where: { if case .needsInput = $0.status { true } else { false } }) {
            return .needsInput
        }
        if sessions.contains(where: { if case .working = $0.status { true } else { false } })
            || workflows.contains(where: { $0.status == .running }) {
            return .working
        }
        return nil
    }

    /// Sessions and workflows that wait for the user. A workflow and its session count once.
    public var waitingCount: Int {
        let sessionIDs = Set(sessions.filter { if case .needsInput = $0.status { true } else { false } }.map(\.id))
        let workflowsAlone = workflows.filter { run in
            run.status == .needsYou && !(run.sessionID.map(sessionIDs.contains) ?? false)
        }
        return sessionIDs.count + workflowsAlone.count
    }

    public var workingCount: Int {
        sessions.filter { if case .working = $0.status { true } else { false } }.count
            + workflows.filter { $0.status == .running }.count
    }

    public var failedCount: Int {
        workflows.filter { $0.status == .failed }.count
    }

    /// The name of the app a session runs in, such as Terminal.
    public func hostName(_ bundleIdentifier: String?) -> String? {
        SessionHost.appName(bundleIdentifier)
    }

    @discardableResult
    public func ingest(_ payload: Data, hostHeader: String? = nil, at date: Date = Date()) -> Bool {
        guard let event = try? decoder.decode(HookEvent.self, from: payload) else {
            return false
        }
        let host = SessionHost.bundleIdentifier(from: hostHeader)
        let alert = board.apply(event, hostBundleIdentifier: host, at: date)
        publishSessions()
        if event.resolvesPendingPermissions {
            permissionQueue.resolveAll(forSession: event.sessionID)
        }
        if let alert {
            onAlert?(renamed(alert))
        }
        return true
    }

    private func renamed(_ alert: ClaudeCodeAlert) -> ClaudeCodeAlert {
        guard let name = sessions.first(where: { $0.id == alert.sessionID })?.projectName, name != alert.projectName else {
            return alert
        }
        return ClaudeCodeAlert(
            kind: alert.kind,
            projectName: name,
            message: alert.message,
            hostBundleIdentifier: alert.hostBundleIdentifier,
            sessionID: alert.sessionID,
            link: alert.link,
            source: alert.source
        )
    }

    /// Takes a run update Kōbō posted to `/kobo/workflow`.
    @discardableResult
    public func ingestWorkflow(_ payload: Data, at date: Date = Date()) -> Bool {
        guard let event = try? decoder.decode(KoboWorkflowEvent.self, from: payload) else {
            return false
        }
        let alert = workflowBoard.apply(event, at: date)
        workflows = workflowBoard.runs
        publishSessions()
        if let alert {
            onAlert?(alert)
        }
        return true
    }

    public func open(_ workflow: KoboWorkflowRun) {
        if let url = workflow.url {
            NSWorkspace.shared.open(url)
        }
    }

    /// A workflow's session shows under its project and workflow, not under the worktree Kōbō made for it.
    private func publishSessions() {
        let names = Dictionary(
            workflows.compactMap { run in run.sessionID.map { ($0, "\(run.projectName) · \(run.workflowName)") } },
            uniquingKeysWith: { first, _ in first }
        )
        sessions = board.sessions.map { session in
            guard let name = names[session.id] else {
                return session
            }
            var renamed = session
            renamed.projectName = name
            return renamed
        }
    }

    public func requestPermission(
        _ payload: Data,
        hostHeader: String? = nil,
        at date: Date = Date(),
        reply: @escaping @MainActor (Data?) -> Void
    ) {
        let host = SessionHost.bundleIdentifier(from: hostHeader)
        if SessionHost.answersPermissions(host) {
            ingest(payload, hostHeader: hostHeader, at: date)
            reply(nil)
            return
        }
        guard
            answersPermissions,
            let prompt = PermissionPrompt(payload: payload, hostBundleIdentifier: host),
            !prompt.needsRewrittenInput
        else {
            reply(nil)
            return
        }
        ingest(payload, hostHeader: hostHeader, at: date)
        permissionQueue.enqueue(prompt, timeout: permissionTimeout, reply: reply)
    }

    public func answer(_ prompt: PermissionPrompt, with decision: PermissionDecision) {
        permissionQueue.resolve(prompt.id, with: decision)
    }

    public func answerInApp(_ prompt: PermissionPrompt) {
        permissionQueue.resolve(prompt.id, with: nil)
        focus(bundleIdentifier: prompt.hostBundleIdentifier, sessionID: prompt.sessionID)
    }

    public func canFocus(_ session: ClaudeCodeSession) -> Bool {
        session.hostBundleIdentifier != nil
    }

    public func focus(_ session: ClaudeCodeSession) {
        focus(bundleIdentifier: session.hostBundleIdentifier, sessionID: session.id)
    }

    public func focus(bundleIdentifier: String?, sessionID: String? = nil) {
        guard let bundleIdentifier else {
            return
        }
        if let sessionURL = SessionHost.sessionURL(bundleIdentifier: bundleIdentifier, sessionID: sessionID) {
            NSWorkspace.shared.open(sessionURL)
            return
        }
        if let running = NSRunningApplication.runningApplications(withBundleIdentifier: bundleIdentifier).first {
            running.activate()
            return
        }
        guard let appURL = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleIdentifier) else {
            return
        }
        NSWorkspace.shared.openApplication(at: appURL, configuration: NSWorkspace.OpenConfiguration())
    }
}
