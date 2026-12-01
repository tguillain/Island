import Foundation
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
    public func ingest(_ payload: Data, at date: Date = Date()) -> Bool {
        guard let event = try? decoder.decode(HookEvent.self, from: payload) else {
            return false
        }
        let alert = board.apply(event, at: date)
        sessions = board.sessions
        if let alert {
            onAlert?(alert)
        }
        return true
    }
}
