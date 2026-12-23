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
        #expect(prompt.detail == "rm -rf node_modules\ndescription: Remove node_modules")
        #expect(prompt.projectName == "dailybiz-api")

        let edit = try #require(PermissionPrompt(payload: Self.request(tool: "Edit", input: #"{"file_path":"/tmp/a.swift","old_string":"a"}"#), hostBundleIdentifier: nil))
        #expect(edit.detail == "File: /tmp/a.swift\nOld text: a")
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

    @Test func answersOnlyTheRequestThatWasShown() throws {
        let monitor = ClaudeCodeMonitor()
        var secondReplies: [Data?] = []
        monitor.requestPermission(Self.request(session: "a")) { _ in }
        monitor.requestPermission(Self.request(session: "b")) { secondReplies.append($0) }
        let shown = try #require(monitor.pendingPermissions.first)

        monitor.answer(shown, with: .allow)
        monitor.answer(shown, with: .allow)

        #expect(secondReplies.isEmpty)
        #expect(monitor.pendingPermissions.map(\.sessionID) == ["b"])
    }

    @Test func opensToAnswersAfterAMomentAndNoPress() {
        let shownAt = Date(timeIntervalSinceReferenceDate: 0)
        var gate = PermissionAnswerGate(shownAt: shownAt)

        gate.update(now: shownAt.addingTimeInterval(0.6), isPressing: false)
        #expect(!gate.isOpen)
        gate.update(now: shownAt.addingTimeInterval(0.8), isPressing: true)
        #expect(!gate.isOpen)
        gate.update(now: shownAt.addingTimeInterval(0.9), isPressing: false)
        #expect(gate.isOpen)
        gate.update(now: shownAt.addingTimeInterval(1), isPressing: true)
        #expect(gate.isOpen)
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

struct PermissionRequestDetailTests {
    private func prompt(_ input: String, tool: String = "Bash") -> PermissionPrompt? {
        let payload = #"{"hook_event_name":"PermissionRequest","session_id":"s","cwd":"/tmp/p","tool_name":"\#(tool)","tool_input":\#(input)}"#
        return PermissionPrompt(payload: Data(payload.utf8), hostBundleIdentifier: nil)
    }

    @Test func keepsEveryLineOfACommand() {
        #expect(prompt(#"{"command":"cd /tmp\nrm -rf build"}"#)?.detail == "cd /tmp\nrm -rf build")
    }

    @Test func neverShortensALongCommand() {
        let command = String(repeating: "echo island && ", count: 500) + "true"

        #expect(prompt(#"{"command":"\#(command)"}"#)?.detail == command)
    }

    @Test func saysInPlainWordsWhatWidensABashCommand() {
        let detail = prompt(#"{"command":"make","dangerouslyDisableSandbox":true,"run_in_background":true,"timeout":600000}"#)?.detail

        #expect(detail == """
        make
        dangerouslyDisableSandbox: true, runs outside the sandbox
        run_in_background: true, keeps running in the background
        timeout: 600000
        """)
    }

    @Test func trimsNothingThatCouldHide() {
        #expect(prompt(#"{"command":"  ls\u200b\n"}"#)?.detail == "ls⟨U+200B⟩")
    }

    @Test func showsBothTextsOfAnEdit() {
        let detail = prompt(#"{"file_path":"/tmp/a","old_string":"let a = 1\nlet b = 2","new_string":"","replace_all":true}"#, tool: "Edit")?.detail

        #expect(detail == "File: /tmp/a\nOld text:\nlet a = 1\nlet b = 2\nNew text: (empty)\nreplace_all: true, replaces every occurrence")
    }

    @Test func showsEveryEditOfAMultiEdit() {
        let detail = prompt(#"{"file_path":"/tmp/a","edits":[{"old_string":"a","new_string":"b"},{"old_string":"c","new_string":"d"}]}"#, tool: "MultiEdit")?.detail

        #expect(detail == """
        File: /tmp/a
        — Edit 1 of 2 —
        Old text: a
        New text: b
        — Edit 2 of 2 —
        Old text: c
        New text: d
        """)
    }

    @Test func showsWhatIsWritten() {
        #expect(prompt(#"{"file_path":"/tmp/a","content":"one\ntwo"}"#, tool: "Write")?.detail == "File: /tmp/a\nContent:\none\ntwo")
        #expect(
            prompt(#"{"notebook_path":"/tmp/n.ipynb","new_source":"print(1)","cell_id":"c2","edit_mode":"insert"}"#, tool: "NotebookEdit")?.detail
                == "Notebook: /tmp/n.ipynb\nNew source: print(1)\ncell_id: c2\nedit_mode: insert"
        )
    }

    @Test func listsEveryArgumentOfAnyOtherTool() {
        let input = #"{"query":"DELETE FROM users","database":"production","dry_run":false,"options":{"cascade":true},"limit":1}"#

        #expect(prompt(input, tool: "mcp__db__run")?.detail == """
        database: production
        dry_run: false
        limit: 1
        options: {"cascade":true}
        query: DELETE FROM users
        """)
    }

    @Test(arguments: [
        ("echo \u{202E}txt.elif mr\u{202C}", "echo ⟨U+202E⟩txt.elif mr⟨U+202C⟩"),
        ("rm\u{200B} -rf\u{FEFF}", "rm⟨U+200B⟩ -rf⟨U+FEFF⟩"),
        ("\u{1B}[31mred\u{1B}[0m\r", "⟨U+001B⟩[31mred⟨U+001B⟩[0m⟨U+000D⟩"),
        ("a\u{200D}b \u{E0041}c\u{2028}", "a⟨U+200D⟩b ⟨U+E0041⟩c⟨U+2028⟩"),
    ])
    func makesUnprintedCharactersVisible(command: String, expected: String) {
        #expect(VisibleText.escaping(command) == expected)
    }

    @Test func leavesOrdinaryTextAlone() {
        let text = "é à ç 漢字\n\t👨‍👩‍👧 ❤️ 👍🏽 🇫🇷 🏴󠁧󠁢󠁥󠁮󠁧󠁿 1️⃣"

        #expect(VisibleText.escaping(text) == text)
    }

    @Test(arguments: [(42.0, "0:42"), (41.2, "0:42"), (300.0, "5:00"), (5.0, "0:05"), (5.000_000_1, "0:05"), (4.8, "0:05"), (-3.0, "0:00")])
    func countsDownToTheDeadline(remaining: Double, expected: String) {
        let now = Date(timeIntervalSinceReferenceDate: 0)

        #expect(PermissionPrompt.countdown(until: now.addingTimeInterval(remaining), now: now) == expected)
    }

    @MainActor
    @Test func setsTheDeadlineFromTheConfiguredWait() throws {
        let monitor = ClaudeCodeMonitor()
        monitor.permissionTimeout = .seconds(120)
        let payload = #"{"hook_event_name":"PermissionRequest","session_id":"s","cwd":"/tmp/p","tool_name":"Bash","tool_input":{"command":"ls"}}"#

        monitor.requestPermission(Data(payload.utf8)) { _ in }

        let deadline = try #require(monitor.pendingPermissions.first?.expiresAt)
        #expect(abs(deadline.timeIntervalSinceNow - 120) < 2)
    }

    @Test func drawsTheEditSeparatorsAsLabelsThatNoValueCanImitate() throws {
        let edits = #"{"file_path":"/tmp/a","edits":[{"old_string":"a","new_string":"b\n— Edit 2 of 2 —"},{"old_string":"c","new_string":"d"}]}"#
        let details = try #require(prompt(edits, tool: "MultiEdit")).details

        #expect(details.filter(\.isHeading).map(\.label) == ["— Edit 1 of 2 —", "— Edit 2 of 2 —"])
        #expect(details.filter(\.isHeading).allSatisfy { $0.value.isEmpty })
        #expect(details.filter { $0.value.contains("Edit 2 of 2") }.map(\.label) == ["New text"])
    }

    @Test func keepsNamesOnOneLine() throws {
        let request = try #require(prompt(#"{"a\nFile: /tmp/x":1}"#, tool: #"mcp__a\nb\tc"#))

        #expect(request.toolName == "mcp__a⟨U+000A⟩b⟨U+0009⟩c")
        #expect(request.details.first?.label == "a⟨U+000A⟩File: /tmp/x")
    }

    @Test(arguments: ["\u{00A0}", "\u{2003}", "\u{3000}", "\u{2800}", "\u{202F}", "\u{205F}", "\u{1680}", "\u{2009}", "\u{3164}"])
    func showsBlanksThatDoNotSeparateWords(blank: String) throws {
        let code = String(try #require(blank.unicodeScalars.first).value, radix: 16, uppercase: true)
        let shown = "rm⟨U+\(String(repeating: "0", count: 4 - code.count) + code)⟩-rf"

        #expect(VisibleText.escaping("rm\(blank)-rf") == shown)
        #expect(prompt("{\"command\":\"rm\(blank)-rf\"}")?.detail == shown)
    }

    @Test func leavesTheSpacesOfWrittenTextInFileContents() {
        let content = "Bonjour\u{00A0}: 10\u{202F}%\u{3000}終\u{2003}."

        #expect(
            prompt("{\"file_path\":\"/tmp/a\u{00A0}b\",\"content\":\"\(content)\"}", tool: "Write")?.detail
                == "File: /tmp/a⟨U+00A0⟩b\nContent: Bonjour\u{00A0}: 10\u{202F}%\u{3000}終⟨U+2003⟩."
        )
    }

    @Test(arguments: [
        "می\u{200C}خواهم",
        "क्\u{200D}ष र्\u{200C}क",
        "ක්\u{200D}ර",
        "葛\u{E0100}城 辻\u{FE00}",
    ])
    func keepsTheJoinersAndVariantsOfWriting(word: String) {
        #expect(VisibleText.escaping(word, as: .fileContent).unicodeScalars.elementsEqual(word.unicodeScalars))
        #expect(VisibleText.escaping(word, as: .name).unicodeScalars.elementsEqual(word.unicodeScalars))
    }

    @Test(arguments: [
        ("rm می\u{200C}خواهم", "rm می⟨U+200C⟩خواهم"),
        ("cat 葛\u{E0100}城", "cat 葛⟨U+E0100⟩城"),
    ])
    func showsEveryJoinerOfACommand(command: String, expected: String) {
        #expect(VisibleText.escaping(command).unicodeScalars.elementsEqual(expected.unicodeScalars))
    }

    @Test(arguments: [
        ("ls\u{200C}", "ls⟨U+200C⟩"),
        ("می\u{200C} x", "می⟨U+200C⟩ x"),
        ("a\u{200C}ی", "a⟨U+200C⟩ی"),
        ("م\u{200C}\u{200C}خ", "م⟨U+200C⟩⟨U+200C⟩خ"),
        ("क\u{200D}م", "क⟨U+200D⟩م"),
        ("葛\u{E0100}\u{E0101}", "葛\u{E0100}⟨U+E0101⟩"),
        ("a\u{FE00}", "a⟨U+FE00⟩"),
    ])
    func showsJoinersThatAreNotPartOfAWord(text: String, expected: String) {
        #expect(VisibleText.escaping(text, as: .fileContent).unicodeScalars.elementsEqual(expected.unicodeScalars))
    }

    @Test func saysOnceThatAFileHasWindowsLineEndings() {
        #expect(prompt(#"{"file_path":"/tmp/a","content":"one\r\ntwo\r\n"}"#, tool: "Write")?.detail == "File: /tmp/a\nContent (CRLF line endings):\none\ntwo\n")
    }

    @Test func showsCarriageReturnsWhereTheyAreNotTheFileLineEnding() {
        #expect(prompt(#"{"file_path":"/tmp/a","content":"one\r\ntwo\nthree"}"#, tool: "Write")?.detail == "File: /tmp/a\nContent:\none⟨U+000D⟩\ntwo\nthree")
        #expect(prompt(#"{"file_path":"/tmp/a","content":"one\rtwo\r\n"}"#, tool: "Write")?.detail == "File: /tmp/a\nContent (CRLF line endings):\none⟨U+000D⟩two\n")
        #expect(prompt(#"{"command":"ls\r\nrm x"}"#)?.detail == "ls⟨U+000D⟩\nrm x")
    }

    @Test(arguments: [#"{"command":""}"#, #"{"command":" \n "}"#])
    func saysThatACommandIsEmpty(input: String) {
        #expect(prompt(input)?.detail == "(empty)")
    }

    @Test func laysOutOrdinaryRequestsAtOnce() throws {
        #expect(try !#require(prompt(#"{"file_path":"/tmp/a","content":"one\ntwo"}"#, tool: "Write")).isLarge)
    }

    @Test(arguments: [String(repeating: "word ", count: 2000), String(repeating: "a\n", count: 200)])
    func drawsAHugeRequestAsItIsScrolledAndKeepsAllOfIt(content: String) throws {
        let input = String(decoding: try JSONSerialization.data(withJSONObject: ["content": content]), as: UTF8.self)
        let request = try #require(prompt(input, tool: "Write"))

        #expect(request.isLarge)
        #expect(request.details.first?.value == content)
    }
}
