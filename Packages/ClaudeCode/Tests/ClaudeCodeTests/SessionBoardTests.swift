import Foundation
import Testing
@testable import ClaudeCode

struct SessionBoardTests {
    private static let start = Date(timeIntervalSinceReferenceDate: 1_000_000)

    private static func event(
        _ name: String,
        session: String = "s1",
        tool: String? = nil,
        message: String? = nil,
        reply: String? = nil
    ) -> HookEvent {
        HookEvent(
            eventName: name,
            sessionID: session,
            workingDirectory: "/Users/me/Projects/dailybiz-api",
            toolName: tool,
            message: message,
            lastAssistantMessage: reply
        )
    }

    @Test func tracksWorkingStatusThroughToolCalls() {
        var board = SessionBoard()

        _ = board.apply(Self.event("UserPromptSubmit"), at: Self.start)
        _ = board.apply(Self.event("PreToolUse", tool: "Bash"), at: Self.start)

        #expect(board.sessions.first?.projectName == "dailybiz-api")
        #expect(board.sessions.first?.status == .working(tool: "Bash"))

        _ = board.apply(Self.event("PostToolUse", tool: "Bash"), at: Self.start)
        #expect(board.sessions.first?.status == .working(tool: nil))
    }

    @Test func alertsWhenActiveSessionNeedsInput() {
        var board = SessionBoard()
        _ = board.apply(Self.event("PreToolUse", tool: "Bash"), at: Self.start)

        let alert = board.apply(Self.event("Notification", message: "Claude needs your permission to use Bash"), at: Self.start)

        #expect(alert == ClaudeCodeAlert(
            kind: .needsInput,
            projectName: "dailybiz-api",
            message: "Claude needs your permission to use Bash",
            hostBundleIdentifier: nil,
            sessionID: "s1"
        ))
        #expect(board.sessions.first?.status == .needsInput(message: "Claude needs your permission to use Bash"))
    }

    @Test func ignoresIdleReminderNotificationsAfterFinishing() {
        var board = SessionBoard()
        _ = board.apply(Self.event("UserPromptSubmit"), at: Self.start)
        _ = board.apply(Self.event("Stop"), at: Self.start)

        let alert = board.apply(Self.event("Notification", message: "Claude is waiting for your input"), at: Self.start.addingTimeInterval(60))

        #expect(alert == nil)
        #expect(board.sessions.first?.status == .finished)
    }

    @Test func alertsOnlyWhenActiveSessionFinishes() {
        var board = SessionBoard()
        _ = board.apply(Self.event("SessionStart"), at: Self.start)

        #expect(board.apply(Self.event("Stop"), at: Self.start) == nil)

        _ = board.apply(Self.event("UserPromptSubmit"), at: Self.start)
        #expect(board.apply(Self.event("Stop"), at: Self.start)?.kind == .finished)
    }

    @Test func summarizesTheLastReplyWhenFinishing() {
        var board = SessionBoard()
        _ = board.apply(Self.event("UserPromptSubmit"), at: Self.start)

        let alert = board.apply(Self.event("Stop", reply: "**Tests pass.**\n\nDetails follow."), at: Self.start)

        #expect(alert?.message == "Tests pass.")
    }

    @Test func pointsAlertsAtTheSessionHost() {
        var board = SessionBoard()
        _ = board.apply(Self.event("UserPromptSubmit"), hostBundleIdentifier: "com.apple.Terminal", at: Self.start)

        #expect(board.apply(Self.event("Stop"), at: Self.start)?.hostBundleIdentifier == "com.apple.Terminal")
    }

    @Test func fallsBackWhenTheReplyIsMissing() {
        var board = SessionBoard()
        _ = board.apply(Self.event("UserPromptSubmit"), at: Self.start)

        #expect(board.apply(Self.event("Stop"), at: Self.start)?.message == SessionBoard.finishedMessage)
    }

    @Test func removesEndedAndStaleSessions() {
        var board = SessionBoard()
        _ = board.apply(Self.event("SessionStart", session: "old"), at: Self.start)
        _ = board.apply(Self.event("SessionStart", session: "ended"), at: Self.start)
        _ = board.apply(Self.event("SessionEnd", session: "ended"), at: Self.start)

        _ = board.apply(Self.event("SessionStart", session: "new"), at: Self.start.addingTimeInterval(SessionBoard.retention + 1))

        #expect(board.sessions.map(\.id) == ["new"])
    }

    @Test func ordersSessionsByMostRecentActivity() {
        var board = SessionBoard()
        _ = board.apply(Self.event("SessionStart", session: "a"), at: Self.start)
        _ = board.apply(Self.event("SessionStart", session: "b"), at: Self.start.addingTimeInterval(10))

        #expect(board.sessions.map(\.id) == ["b", "a"])
    }
}
