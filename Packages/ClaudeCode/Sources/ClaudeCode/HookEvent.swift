import Foundation

enum HookEventKind: String, Sendable {
    case sessionStart = "SessionStart"
    case userPromptSubmit = "UserPromptSubmit"
    case preToolUse = "PreToolUse"
    case postToolUse = "PostToolUse"
    case notification = "Notification"
    case permissionRequest = "PermissionRequest"
    case stop = "Stop"
    case sessionEnd = "SessionEnd"
}

struct HookEvent: Decodable, Sendable, Equatable {
    let eventName: String
    let sessionID: String
    let workingDirectory: String?
    let toolName: String?
    let message: String?
    let lastAssistantMessage: String?

    var kind: HookEventKind? {
        HookEventKind(rawValue: eventName)
    }

    var resolvesPendingPermissions: Bool {
        switch kind {
        case .postToolUse, .stop, .userPromptSubmit, .sessionEnd:
            true
        case .sessionStart, .preToolUse, .notification, .permissionRequest, nil:
            false
        }
    }

    private enum CodingKeys: String, CodingKey {
        case eventName = "hook_event_name"
        case sessionID = "session_id"
        case workingDirectory = "cwd"
        case toolName = "tool_name"
        case message
        case lastAssistantMessage = "last_assistant_message"
    }
}
