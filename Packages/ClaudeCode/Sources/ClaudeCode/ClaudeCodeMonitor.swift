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
    public private(set) var pendingPermissions: [PermissionPrompt] = []
    @ObservationIgnored public var onAlert: (@MainActor (ClaudeCodeAlert) -> Void)?
    @ObservationIgnored public var answersPermissions = true
    @ObservationIgnored public var permissionTimeout: Duration = .seconds(60)
    @ObservationIgnored private let permissionQueue = PermissionQueue()
    @ObservationIgnored private var board = SessionBoard()
    @ObservationIgnored private let decoder = JSONDecoder()

    public init() {
        permissionQueue.onChange = { [weak self] prompts in
            self?.pendingPermissions = prompts
        }
    }

    public var headline: ClaudeCodeHeadline? {
        if !pendingPermissions.isEmpty {
            return .needsInput
        }
        if sessions.contains(where: { if case .needsInput = $0.status { true } else { false } }) {
            return .needsInput
        }
        if sessions.contains(where: { if case .working = $0.status { true } else { false } }) {
            return .working
        }
        return nil
    }

    @discardableResult
    public func ingest(_ payload: Data, hostHeader: String? = nil, at date: Date = Date()) -> Bool {
        guard let event = try? decoder.decode(HookEvent.self, from: payload) else {
            return false
        }
        let host = SessionHost.bundleIdentifier(from: hostHeader)
        let alert = board.apply(event, hostBundleIdentifier: host, at: date)
        sessions = board.sessions
        if event.resolvesPendingPermissions {
            permissionQueue.resolveAll(forSession: event.sessionID)
        }
        if let alert {
            onAlert?(alert)
        }
        return true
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
