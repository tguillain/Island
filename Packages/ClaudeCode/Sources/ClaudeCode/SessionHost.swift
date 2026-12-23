import AppKit

enum SessionHost {
    private static let terminalProgramBundles = [
        "Apple_Terminal": "com.apple.Terminal",
        "iTerm.app": "com.googlecode.iterm2",
        "vscode": "com.microsoft.VSCode",
        "WarpTerminal": "dev.warp.Warp-Stable",
        "ghostty": "com.mitchellh.ghostty",
        "WezTerm": "com.github.wez.wezterm",
        "Hyper": "co.zeit.hyper",
    ]

    /// Apps that drive Claude Code themselves and show their own permission prompts, reached per session by a link.
    private static let sessionLinks = [
        "com.tguillain.kobo": "kobo://session/",
    ]

    /// Whether the host answers permission requests in its own window, so Island must not hold them.
    static func answersPermissions(_ bundleIdentifier: String?) -> Bool {
        bundleIdentifier.map { sessionLinks[$0] != nil } ?? false
    }

    /// The link that opens this very session in its host, for hosts that have one.
    static func sessionURL(bundleIdentifier: String?, sessionID: String?) -> URL? {
        guard let bundleIdentifier, let sessionID, !sessionID.isEmpty,
              let prefix = sessionLinks[bundleIdentifier],
              let encoded = sessionID.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) else {
            return nil
        }
        return URL(string: prefix + encoded)
    }

    /// The name the Finder gives the app a session runs in.
    static func appName(_ bundleIdentifier: String?) -> String? {
        guard let bundleIdentifier,
              let appURL = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleIdentifier)
        else {
            return nil
        }
        return FileManager.default.displayName(atPath: appURL.path).replacingOccurrences(of: ".app", with: "")
    }

    static func bundleIdentifier(from hostHeader: String?) -> String? {
        guard let host = hostHeader?.trimmingCharacters(in: .whitespaces), !host.isEmpty else {
            return nil
        }
        if let bundle = terminalProgramBundles[host] {
            return bundle
        }
        return host.contains(".") ? host : nil
    }
}
