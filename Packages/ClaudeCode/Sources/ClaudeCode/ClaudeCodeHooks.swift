import Foundation

public enum ClaudeCodeHooks {
    public static let port: UInt16 = 47823
    public static let eventsPath = "/claude-code/events"
    public static let permissionPath = "/claude-code/permission"
    /// Where Kōbō reports the workflows it runs.
    public static let koboWorkflowPath = "/kobo/workflow"
    public static let events = ["SessionStart", "UserPromptSubmit", "PreToolUse", "PostToolUse", "Notification", "Stop", "SessionEnd"]
    public static let permissionEvent = HookEventKind.permissionRequest.rawValue
    public static let allEvents = events + [permissionEvent]
    public static let maximumPermissionWaitSeconds = 300

    public static let hostHeaderName = "X-Island-Host"

    private static var hostHeader: String {
        "-H \"\(hostHeaderName): ${__CFBundleIdentifier:-$TERM_PROGRAM}\""
    }

    public static var command: String {
        "curl -s -m 1 -o /dev/null -X POST -H 'Content-Type: application/json' -H 'Expect:' \(hostHeader) --data-binary @- http://127.0.0.1:\(port)\(eventsPath) || true"
    }

    public static var permissionCommand: String {
        "curl -s -m \(maximumPermissionWaitSeconds + 30) -X POST -H 'Content-Type: application/json' -H 'Expect:' \(hostHeader) --data-binary @- http://127.0.0.1:\(port)\(permissionPath) || true"
    }

    public static func command(for event: String) -> String {
        event == permissionEvent ? permissionCommand : command
    }

    public static var userSettingsURL: URL {
        FileManager.default.homeDirectoryForCurrentUser.appending(path: ".claude/settings.json")
    }

    public static func missingEvents(settingsURL: URL = userSettingsURL) -> [String] {
        guard let data = try? Data(contentsOf: settingsURL) else {
            return allEvents
        }
        return missingEvents(inSettings: data)
    }

    static func missingEvents(inSettings data: Data) -> [String] {
        guard
            let settings = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let hooks = settings["hooks"] as? [String: Any]
        else {
            return allEvents
        }
        return allEvents.filter { event in
            let groups = hooks[event] as? [[String: Any]] ?? []
            let commands = groups.flatMap { $0["hooks"] as? [[String: Any]] ?? [] }.compactMap { $0["command"] as? String }
            return !commands.contains(command(for: event))
        }
    }
}
