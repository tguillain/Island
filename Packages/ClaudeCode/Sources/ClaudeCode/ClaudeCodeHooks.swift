import Foundation

public enum ClaudeCodeHooks {
    public static let port: UInt16 = 47823
    public static let eventsPath = "/claude-code/events"
    public static let events = ["SessionStart", "UserPromptSubmit", "PreToolUse", "PostToolUse", "Notification", "Stop", "SessionEnd"]

    public static let hostHeaderName = "X-Island-Host"

    public static var command: String {
        "curl -s -m 1 -o /dev/null -X POST -H 'Content-Type: application/json' -H 'Expect:' -H \"\(hostHeaderName): ${__CFBundleIdentifier:-$TERM_PROGRAM}\" --data-binary @- http://127.0.0.1:\(port)\(eventsPath) || true"
    }

    public static var userSettingsURL: URL {
        FileManager.default.homeDirectoryForCurrentUser.appending(path: ".claude/settings.json")
    }

    public static func missingEvents(settingsURL: URL = userSettingsURL) -> [String] {
        guard let data = try? Data(contentsOf: settingsURL) else {
            return events
        }
        return missingEvents(inSettings: data)
    }

    static func missingEvents(inSettings data: Data) -> [String] {
        guard
            let settings = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let hooks = settings["hooks"] as? [String: Any]
        else {
            return events
        }
        return events.filter { event in
            let groups = hooks[event] as? [[String: Any]] ?? []
            let commands = groups.flatMap { $0["hooks"] as? [[String: Any]] ?? [] }.compactMap { $0["command"] as? String }
            return !commands.contains(command)
        }
    }
}
