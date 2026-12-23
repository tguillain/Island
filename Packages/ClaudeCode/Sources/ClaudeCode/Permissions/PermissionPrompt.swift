import Foundation

public struct PermissionPrompt: Identifiable, Sendable, Equatable {
    static let toolsNeedingRewrittenInput: Set<String> = ["AskUserQuestion", "ExitPlanMode"]

    public let id: UUID
    public let sessionID: String
    public let projectName: String
    public let toolName: String
    /// Everything the user is asked to accept, unprinted characters made visible.
    public let details: [PermissionDetail]
    /// Too long to lay out in one go: it is then drawn as it is scrolled through.
    public let isLarge: Bool
    public let hostBundleIdentifier: String?
    /// When the request is handed back to Claude Code if nobody answers.
    public internal(set) var expiresAt = Date.distantFuture

    init?(payload: Data, hostBundleIdentifier: String?, id: UUID = UUID()) {
        guard
            let object = try? JSONSerialization.jsonObject(with: payload) as? [String: Any],
            object["hook_event_name"] as? String == HookEventKind.permissionRequest.rawValue,
            let sessionID = object["session_id"] as? String,
            let toolName = object["tool_name"] as? String
        else {
            return nil
        }
        self.id = id
        self.sessionID = sessionID
        self.projectName = VisibleText.escaping(SessionBoard.projectName(from: object["cwd"] as? String), as: .name)
        self.toolName = VisibleText.escaping(toolName, as: .name)
        self.details = PermissionDetail.list(toolName: toolName, input: object["tool_input"] as? [String: Any] ?? [:])
        self.isLarge = Self.isTooLargeToLayOutAtOnce(details)
        self.hostBundleIdentifier = hostBundleIdentifier
    }

    private static func isTooLargeToLayOutAtOnce(_ details: [PermissionDetail]) -> Bool {
        var length = 0
        var lines = 0
        for detail in details {
            length += detail.value.utf8.count
            lines += 1 + detail.value.utf8.count { $0 == UInt8(ascii: "\n") }
        }
        return length > 6000 || lines > 120
    }

    var needsRewrittenInput: Bool {
        Self.toolsNeedingRewrittenInput.contains(toolName)
    }

    /// The details as plain text.
    public var detail: String? {
        details.isEmpty ? nil : details.map(\.text).joined(separator: "\n")
    }

    /// Time left to answer, as a countdown: "0:42".
    public static func countdown(until deadline: Date, now: Date) -> String {
        // A timer's date can be a hair off the whole second it stands for.
        let seconds = max(0, Int((deadline.timeIntervalSince(now) - 0.01).rounded(.up)))
        return "\(seconds / 60):" + (seconds % 60 < 10 ? "0" : "") + "\(seconds % 60)"
    }
}

public enum PermissionDecision: Sendable, Equatable {
    case allow
    case deny

    static let denialMessage = "Denied from Island"

    var hookResponse: Data? {
        let decision = switch self {
        case .allow:
            PermissionHookOutput.Decision(behavior: "allow", message: nil)
        case .deny:
            PermissionHookOutput.Decision(behavior: "deny", message: Self.denialMessage)
        }
        let output = PermissionHookOutput(hookSpecificOutput: .init(hookEventName: HookEventKind.permissionRequest.rawValue, decision: decision))
        return try? JSONEncoder().encode(output)
    }
}

struct PermissionHookOutput: Encodable {
    struct Specific: Encodable {
        let hookEventName: String
        let decision: Decision
    }

    struct Decision: Encodable {
        let behavior: String
        let message: String?
    }

    let hookSpecificOutput: Specific
}
