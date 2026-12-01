import Foundation

public struct PermissionPrompt: Identifiable, Sendable, Equatable {
    static let toolsNeedingRewrittenInput: Set<String> = ["AskUserQuestion", "ExitPlanMode"]
    private static let detailKeys = ["command", "file_path", "notebook_path", "url", "pattern", "path", "query", "description"]

    public let id: UUID
    public let sessionID: String
    public let projectName: String
    public let toolName: String
    public let detail: String?
    public let hostBundleIdentifier: String?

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
        self.projectName = SessionBoard.projectName(from: object["cwd"] as? String)
        self.toolName = toolName
        self.detail = Self.detail(from: object["tool_input"] as? [String: Any] ?? [:])
        self.hostBundleIdentifier = hostBundleIdentifier
    }

    var needsRewrittenInput: Bool {
        Self.toolsNeedingRewrittenInput.contains(toolName)
    }

    private static func detail(from input: [String: Any]) -> String? {
        let value = detailKeys.lazy.compactMap { input[$0] as? String }.first { !$0.isEmpty }
        return value.map { $0.components(separatedBy: .newlines).joined(separator: " ").trimmingCharacters(in: .whitespaces) }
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
