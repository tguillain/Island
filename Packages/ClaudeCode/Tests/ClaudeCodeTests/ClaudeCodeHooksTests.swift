import Foundation
import Testing
@testable import ClaudeCode

struct ClaudeCodeHooksTests {
    private static func settings(events: [String], command: String = ClaudeCodeHooks.command) -> Data {
        let hooks = Dictionary(uniqueKeysWithValues: events.map { event in
            (event, [["hooks": [["type": "command", "command": command]]]])
        })
        return try! JSONSerialization.data(withJSONObject: ["hooks": hooks])
    }

    @Test func reportsNothingMissingWhenEveryEventIsHooked() {
        #expect(ClaudeCodeHooks.missingEvents(inSettings: Self.settings(events: ClaudeCodeHooks.events)).isEmpty)
    }

    @Test func listsEventsWithoutIslandHook() {
        let data = Self.settings(events: ["SessionStart", "Stop"])

        #expect(ClaudeCodeHooks.missingEvents(inSettings: data) == ["UserPromptSubmit", "PreToolUse", "PostToolUse", "Notification", "SessionEnd"])
    }

    @Test func ignoresOtherAppsHooks() {
        let data = Self.settings(events: ClaudeCodeHooks.events, command: "/usr/local/bin/other-hook")

        #expect(ClaudeCodeHooks.missingEvents(inSettings: data) == ClaudeCodeHooks.events)
    }

    @Test func treatsUnreadableSettingsAsMissingEverything() {
        #expect(ClaudeCodeHooks.missingEvents(inSettings: Data("not json".utf8)) == ClaudeCodeHooks.events)
        #expect(ClaudeCodeHooks.missingEvents(settingsURL: URL(fileURLWithPath: "/nonexistent/settings.json")) == ClaudeCodeHooks.events)
    }
}
