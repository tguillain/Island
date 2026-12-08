import Foundation
import Testing
@testable import ClaudeCode

@MainActor
struct ClaudeCodeMonitorTests {
    private static func payload(_ json: String) -> Data {
        Data(json.utf8)
    }

    @Test func decodesHookPayloadAndForwardsAlert() {
        let monitor = ClaudeCodeMonitor()
        var alerts: [ClaudeCodeAlert] = []
        monitor.onAlert = { alerts.append($0) }

        monitor.ingest(Self.payload(#"{"hook_event_name":"PreToolUse","session_id":"abc","cwd":"/tmp/island-app","tool_name":"Edit","tool_input":{"file_path":"a.swift"}}"#))
        monitor.ingest(Self.payload(#"{"hook_event_name":"Stop","session_id":"abc","cwd":"/tmp/island-app","stop_hook_active":false,"last_assistant_message":"Done."}"#))

        #expect(monitor.sessions.map(\.projectName) == ["island-app"])
        #expect(alerts.map(\.kind) == [.finished])
        #expect(alerts.map(\.message) == ["Done."])
        #expect(monitor.headline == nil)
    }

    @Test func reportsMostUrgentHeadline() {
        let monitor = ClaudeCodeMonitor()

        monitor.ingest(Self.payload(#"{"hook_event_name":"UserPromptSubmit","session_id":"a","prompt":"hi"}"#))
        #expect(monitor.headline == .working)

        monitor.ingest(Self.payload(#"{"hook_event_name":"Notification","session_id":"b","message":"Needs approval"}"#))
        #expect(monitor.headline == .working)

        monitor.ingest(Self.payload(#"{"hook_event_name":"Notification","session_id":"a","message":"Needs approval"}"#))
        #expect(monitor.headline == .needsInput)
    }

    @Test func remembersTheHostApplication() {
        let monitor = ClaudeCodeMonitor()

        monitor.ingest(Self.payload(#"{"hook_event_name":"UserPromptSubmit","session_id":"a"}"#), hostHeader: "Apple_Terminal")
        monitor.ingest(Self.payload(#"{"hook_event_name":"Stop","session_id":"a"}"#), hostHeader: "")

        let session = monitor.sessions.first
        #expect(session?.hostBundleIdentifier == "com.apple.Terminal")
        #expect(session.map(monitor.canFocus) == true)
    }

    @Test func letsKoboAnswerItsOwnPermissionsButStillAlerts() {
        let monitor = ClaudeCodeMonitor()
        var alerts: [ClaudeCodeAlert] = []
        monitor.onAlert = { alerts.append($0) }
        var replies: [Data?] = []

        monitor.requestPermission(
            Self.payload(#"{"hook_event_name":"PermissionRequest","session_id":"k1","cwd":"/tmp/kobo-app","tool_name":"Bash","tool_input":{"command":"ls"}}"#),
            hostHeader: "com.tguillain.kobo"
        ) { replies.append($0) }

        #expect(replies.count == 1)
        #expect(replies.first == .some(nil))
        #expect(alerts.map(\.kind) == [.needsInput])
        #expect(alerts.first?.sessionID == "k1")
    }

    @Test func rejectsMalformedPayloads() {
        let monitor = ClaudeCodeMonitor()

        #expect(monitor.ingest(Self.payload("not json")) == false)
        #expect(monitor.ingest(Self.payload(#"{"hook_event_name":"Stop"}"#)) == false)
        #expect(monitor.sessions.isEmpty)
    }
}
