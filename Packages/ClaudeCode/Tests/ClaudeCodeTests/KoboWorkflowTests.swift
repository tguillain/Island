import Foundation
import Testing
@testable import ClaudeCode

@MainActor
struct KoboWorkflowTests {
    private static func event(_ status: String, step: String? = nil, index: Int? = nil, message: String? = nil, session: String? = "s1") -> Data {
        var object: [String: Any] = [
            "run_id": "r1",
            "workflow": "Release",
            "project": "island",
            "repository_path": "/tmp/island",
            "status": status,
            "step_count": 4,
        ]
        object["step"] = step
        object["step_index"] = index
        object["message"] = message
        object["session_id"] = session
        return try! JSONSerialization.data(withJSONObject: object)
    }

    @Test func followsARunToItsEnd() {
        let monitor = ClaudeCodeMonitor()
        var alerts: [ClaudeCodeAlert] = []
        monitor.onAlert = { alerts.append($0) }

        #expect(monitor.ingestWorkflow(Self.event("running", step: "Tests", index: 2)))
        #expect(monitor.workflows.first?.summary == "Step 2 of 4 · Tests")
        #expect(monitor.headline == .working)

        monitor.ingestWorkflow(Self.event("needs_you", step: "Approve", index: 3))
        #expect(monitor.headline == .needsInput)
        #expect(alerts.isEmpty)

        monitor.ingestWorkflow(Self.event("finished"))
        #expect(monitor.headline == nil)
        #expect(alerts.map(\.kind) == [.finished])
        #expect(alerts.first?.source == .koboWorkflow)
        #expect(alerts.first?.link?.absoluteString == "kobo://workflow?path=/tmp/island")
    }

    @Test func alertsOnceWhenARunFails() {
        let monitor = ClaudeCodeMonitor()
        var alerts: [ClaudeCodeAlert] = []
        monitor.onAlert = { alerts.append($0) }

        monitor.ingestWorkflow(Self.event("failed", message: "Tests failed"))
        monitor.ingestWorkflow(Self.event("failed", message: "Tests failed"))

        #expect(alerts.map(\.kind) == [.failed])
        #expect(alerts.map(\.message) == ["Tests failed"])
    }

    @Test func doesNotAlertWhenStoppedByTheUser() {
        let monitor = ClaudeCodeMonitor()
        var alerts: [ClaudeCodeAlert] = []
        monitor.onAlert = { alerts.append($0) }

        monitor.ingestWorkflow(Self.event("running"))
        monitor.ingestWorkflow(Self.event("stopped"))

        #expect(alerts.isEmpty)
    }

    @Test func namesTheWorkflowSessionAfterItsProject() {
        let monitor = ClaudeCodeMonitor()
        var alerts: [ClaudeCodeAlert] = []
        monitor.onAlert = { alerts.append($0) }

        monitor.ingestWorkflow(Self.event("running", step: "Code", index: 1))
        monitor.ingest(Data(#"{"hook_event_name":"UserPromptSubmit","session_id":"s1","cwd":"/tmp/island/.claude/worktrees/kobo-wf-1a2b3c"}"#.utf8))
        monitor.ingest(Data(#"{"hook_event_name":"Notification","session_id":"s1","message":"Approve the plan"}"#.utf8), hostHeader: "com.tguillain.kobo")

        #expect(monitor.sessions.first?.projectName == "island · Release")
        #expect(alerts.last?.projectName == "island · Release")
    }

    @Test func ignoresPayloadsThatAreNotRuns() {
        let monitor = ClaudeCodeMonitor()
        #expect(!monitor.ingestWorkflow(Data(#"{"hook_event_name":"Stop","session_id":"a"}"#.utf8)))
        #expect(monitor.workflows.isEmpty)
    }
}
