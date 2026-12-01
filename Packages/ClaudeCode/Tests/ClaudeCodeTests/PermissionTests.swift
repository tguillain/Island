import Foundation
import Testing
@testable import ClaudeCode

@MainActor
struct PermissionTests {
    private static func request(tool: String = "Bash", input: String = #"{"command":"rm -rf node_modules","description":"Remove node_modules"}"#, session: String = "s1") -> Data {
        Data(#"{"hook_event_name":"PermissionRequest","session_id":"\#(session)","cwd":"/Users/me/Projects/dailybiz-api","permission_mode":"default","tool_name":"\#(tool)","tool_input":\#(input)}"#.utf8)
    }

    private static func event(_ name: String, session: String = "s1") -> Data {
        Data(#"{"hook_event_name":"\#(name)","session_id":"\#(session)"}"#.utf8)
    }

    private static func json(_ data: Data?) -> NSDictionary? {
        data.flatMap { try? JSONSerialization.jsonObject(with: $0) as? NSDictionary }
    }

    @Test func parsesPromptWithMostUsefulDetail() throws {
        let prompt = try #require(PermissionPrompt(payload: Self.request(), hostBundleIdentifier: "com.apple.Terminal"))

        #expect(prompt.toolName == "Bash")
        #expect(prompt.detail == "rm -rf node_modules")
        #expect(prompt.projectName == "dailybiz-api")

        let edit = try #require(PermissionPrompt(payload: Self.request(tool: "Edit", input: #"{"file_path":"/tmp/a.swift","old_string":"a"}"#), hostBundleIdentifier: nil))
        #expect(edit.detail == "/tmp/a.swift")
    }

    @Test func encodesDocumentedAllowAndDenyShapes() {
        let allow = Self.json(PermissionDecision.allow.hookResponse)
        let deny = Self.json(PermissionDecision.deny.hookResponse)

        #expect(allow == ["hookSpecificOutput": ["hookEventName": "PermissionRequest", "decision": ["behavior": "allow"]]])
        #expect(deny == ["hookSpecificOutput": ["hookEventName": "PermissionRequest", "decision": ["behavior": "deny", "message": "Denied from Island"]]])
    }

    @Test func holdsTheRequestUntilAnswered() throws {
        let monitor = ClaudeCodeMonitor()
        var replies: [Data?] = []

        monitor.requestPermission(Self.request(), hostHeader: "Apple_Terminal") { replies.append($0) }

        let prompt = try #require(monitor.pendingPermissions.first)
        #expect(replies.isEmpty)
        #expect(monitor.headline == .needsInput)
        #expect(prompt.hostBundleIdentifier == "com.apple.Terminal")

        monitor.answer(prompt, with: .allow)
        #expect(Self.json(replies.first ?? nil)?.value(forKeyPath: "hookSpecificOutput.decision.behavior") as? String == "allow")
        #expect(monitor.pendingPermissions.isEmpty)

        monitor.answer(prompt, with: .deny)
        #expect(replies.count == 1)
    }

    @Test func givesNoDecisionAfterTimeout() async {
        let monitor = ClaudeCodeMonitor()
        monitor.permissionTimeout = .milliseconds(20)
        var replies: [Data?] = []

        monitor.requestPermission(Self.request()) { replies.append($0) }
        try? await Task.sleep(for: .milliseconds(200))

        #expect(replies.count == 1)
        #expect(replies.first == .some(nil))
        #expect(monitor.pendingPermissions.isEmpty)
    }

    @Test func releasesPromptWhenAnsweredElsewhere() {
        let monitor = ClaudeCodeMonitor()
        var replies: [Data?] = []
        monitor.requestPermission(Self.request(session: "a")) { replies.append($0) }
        monitor.requestPermission(Self.request(session: "b")) { replies.append($0) }

        monitor.ingest(Self.event("Notification", session: "a"))
        #expect(monitor.pendingPermissions.count == 2)

        monitor.ingest(Self.event("PostToolUse", session: "a"))
        #expect(monitor.pendingPermissions.map(\.sessionID) == ["b"])
        #expect(replies == [nil])
    }

    @Test(arguments: ["AskUserQuestion", "ExitPlanMode"])
    func leavesToolsThatNeedRewrittenInputToTheApp(tool: String) {
        let monitor = ClaudeCodeMonitor()
        var replies: [Data?] = []

        monitor.requestPermission(Self.request(tool: tool, input: "{}")) { replies.append($0) }

        #expect(replies == [nil])
        #expect(monitor.pendingPermissions.isEmpty)
    }

    @Test func repliesImmediatelyWhenTurnedOff() {
        let monitor = ClaudeCodeMonitor()
        monitor.answersPermissions = false
        var replies: [Data?] = []

        monitor.requestPermission(Self.request()) { replies.append($0) }

        #expect(replies == [nil])
        #expect(monitor.pendingPermissions.isEmpty)
    }

    @Test func permissionRequestMarksSessionWithoutDuplicateAlert() {
        let monitor = ClaudeCodeMonitor()
        var alerts: [ClaudeCodeAlert] = []
        monitor.onAlert = { alerts.append($0) }

        monitor.requestPermission(Self.request()) { _ in }

        #expect(monitor.sessions.first?.status == .needsInput(message: "Permission needed: Bash"))
        #expect(alerts.isEmpty)
    }
}
