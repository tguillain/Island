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
