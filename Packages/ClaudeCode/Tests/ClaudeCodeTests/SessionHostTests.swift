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
}
