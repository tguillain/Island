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
    @ObservationIgnored public var onAlert: (@MainActor (ClaudeCodeAlert) -> Void)?
    @ObservationIgnored private var board = SessionBoard()
    @ObservationIgnored private let decoder = JSONDecoder()

    public init() {}

    public var headline: ClaudeCodeHeadline? {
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
        if let alert {
            onAlert?(alert)
        }
        return true
    }

    public func canFocus(_ session: ClaudeCodeSession) -> Bool {
        session.hostBundleIdentifier != nil
    }

    public func focus(_ session: ClaudeCodeSession) {
        guard let bundleIdentifier = session.hostBundleIdentifier else {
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
