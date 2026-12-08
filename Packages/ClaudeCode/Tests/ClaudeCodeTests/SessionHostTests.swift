import Testing
@testable import ClaudeCode

struct SessionHostTests {
    @Test(arguments: [
        ("com.anthropic.claudefordesktop", "com.anthropic.claudefordesktop"),
        ("com.apple.Terminal", "com.apple.Terminal"),
        ("Apple_Terminal", "com.apple.Terminal"),
        ("iTerm.app", "com.googlecode.iterm2"),
        ("vscode", "com.microsoft.VSCode"),
    ])
    func resolvesBundleIdentifiers(header: String, expected: String) {
        #expect(SessionHost.bundleIdentifier(from: header) == expected)
    }

    @Test(arguments: [nil, "", "  ", "tmux"])
    func ignoresUnknownHosts(header: String?) {
        #expect(SessionHost.bundleIdentifier(from: header) == nil)
    }

    @Test func linksKoboSessions() {
        #expect(SessionHost.answersPermissions("com.tguillain.kobo"))
        #expect(!SessionHost.answersPermissions("com.apple.Terminal"))
        #expect(SessionHost.sessionURL(bundleIdentifier: "com.tguillain.kobo", sessionID: "abc-1")?.absoluteString == "kobo://session/abc-1")
        #expect(SessionHost.sessionURL(bundleIdentifier: "com.apple.Terminal", sessionID: "abc-1") == nil)
    }
}
