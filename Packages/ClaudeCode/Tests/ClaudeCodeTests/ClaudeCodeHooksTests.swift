import Foundation
import Testing
@testable import ClaudeCode

struct ClaudeCodeHooksTests {
    private static func settings(events: [String], command: ((String) -> String)? = nil) -> Data {
        let hooks = Dictionary(uniqueKeysWithValues: events.map { event in
            (event, [["hooks": [["type": "command", "command": command?(event) ?? ClaudeCodeHooks.command(for: event)]]]])
        })
        return (try? JSONSerialization.data(withJSONObject: ["hooks": hooks])) ?? Data()
    }

    @Test func reportsNothingMissingWhenEveryEventIsHooked() {
        #expect(ClaudeCodeHooks.missingEvents(inSettings: Self.settings(events: ClaudeCodeHooks.allEvents)).isEmpty)
    }

    @Test func listsEventsWithoutIslandHook() {
        let data = Self.settings(events: ["SessionStart", "Stop"])

        #expect(ClaudeCodeHooks.missingEvents(inSettings: data) == ["UserPromptSubmit", "PreToolUse", "PostToolUse", "Notification", "SessionEnd", "PermissionRequest"])
    }

    @Test func requiresThePermissionCommandOnPermissionRequest() {
        let data = Self.settings(events: ClaudeCodeHooks.allEvents) { _ in ClaudeCodeHooks.command }

        #expect(ClaudeCodeHooks.missingEvents(inSettings: data) == ["PermissionRequest"])
    }

    @Test func treatsOutdatedIslandCommandAsMissing() {
        let outdated = "curl -s -m 1 -o /dev/null -X POST --data-binary @- http://127.0.0.1:47823/claude-code/events || true"

        #expect(ClaudeCodeHooks.missingEvents(inSettings: Self.settings(events: ClaudeCodeHooks.events) { _ in outdated }).count == ClaudeCodeHooks.allEvents.count)
    }

    @Test func commandsForwardTheHostApplication() {
        let header = #"-H "X-Island-Host: ${__CFBundleIdentifier:-$TERM_PROGRAM}""#

        #expect(ClaudeCodeHooks.command.contains(header))
        #expect(ClaudeCodeHooks.permissionCommand.contains(header))
    }

    @Test func permissionCommandPrintsTheResponseAndOutlastsIslandTimeout() {
        #expect(!ClaudeCodeHooks.permissionCommand.contains("-o /dev/null"))
        #expect(ClaudeCodeHooks.permissionCommand.contains("-m \(ClaudeCodeHooks.maximumPermissionWaitSeconds + 30) "))
        #expect(ClaudeCodeHooks.permissionCommand.contains("127.0.0.1:47823/claude-code/permission"))
    }

    @Test func ignoresOtherAppsHooks() {
        let data = Self.settings(events: ClaudeCodeHooks.allEvents) { _ in "/usr/local/bin/other-hook" }

        #expect(ClaudeCodeHooks.missingEvents(inSettings: data) == ClaudeCodeHooks.allEvents)
    }

    @Test func treatsUnreadableSettingsAsMissingEverything() {
        #expect(ClaudeCodeHooks.missingEvents(inSettings: Data("not json".utf8)) == ClaudeCodeHooks.allEvents)
        #expect(ClaudeCodeHooks.missingEvents(settingsURL: URL(fileURLWithPath: "/nonexistent/settings.json")) == ClaudeCodeHooks.allEvents)
    }
}
