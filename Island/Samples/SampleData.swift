#if DEBUG
import AppKit
import AppleMusic
import AudioOutput
import ClaudeCode
import FileShelf
import GitHub
import NotchPanel

/// Made-up content for the sample renderings, kept in throwaway defaults and folders.
@MainActor
enum SampleData {
    private final class Clock {
        var date = Date()
    }

    private static let suitePrefix = "com.tguillain.Island.samples"
    private static var suiteNames: [String] = []
    static let notch = CGSize(width: 185, height: 32)
    static let folder = FileManager.default.temporaryDirectory.appending(path: "IslandSamples", directoryHint: .isDirectory)

    static func cleanUp() {
        suiteNames.forEach { UserDefaults.standard.removePersistentDomain(forName: $0) }
        try? FileManager.default.removeItem(at: folder)
    }

    static func defaults() -> UserDefaults {
        let name = "\(suitePrefix).\(suiteNames.count)"
        suiteNames.append(name)
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    static func model(
        notch: CGSize = notch,
        hasNotch: Bool = true,
        player: AppleMusicPlayer? = nil,
        claudeCode: ClaudeCodeMonitor? = nil,
        gitHub: GitHubMonitor? = nil,
        shelf: ShelfStore? = nil,
        alerts: [IslandAlert] = []
    ) -> IslandModel {
        let defaults = defaults()
        let settings = IslandSettings(defaults: defaults)
        settings.hapticFeedback = false
        let alertHistory = AlertHistory(defaults: defaults)
        alerts.reversed().forEach(alertHistory.record)
        let model = IslandModel(
            geometry: NotchGeometry(screenFrame: CGRect(x: 0, y: 0, width: 1512, height: 982), notchSize: notch, hasNotch: hasNotch),
            player: player ?? AppleMusicPlayer(),
            audioOutput: .preview(devices: [AudioOutputDevice(id: 1, name: "AirPods Pro", transport: .bluetooth)]),
            claudeCode: claudeCode ?? ClaudeCodeMonitor(),
            gitHub: gitHub ?? .preview(pullRequests: []),
            shelf: shelf ?? emptyShelf(),
            settings: settings,
            updater: nil,
            alertHistory: alertHistory
        )
        model.hookSettingsURL = hookSettings()
        return model
    }

    static func open(_ model: IslandModel, on page: IslandPage) -> IslandModel {
        model.select(page)
        model.pointerChanged(isInside: true)
        model.select(page)
        return model
    }

    static func player() -> AppleMusicPlayer {
        .preview(
            track: Track(title: "Midnight Drive", artist: "Neon Harbor", album: "Coastline", duration: 214),
            artwork: artwork(),
            position: 83,
            isFavorite: true,
            isShuffled: true,
            repeatMode: .off
        )
    }

    private static let terminal = "com.apple.Terminal"

    private static func ingest(_ monitor: ClaudeCodeMonitor, _ payload: String, host: String = terminal, age: TimeInterval) {
        monitor.ingest(Data(payload.utf8), hostHeader: host, at: Date().addingTimeInterval(-age))
    }

    static func claudeWorking() -> ClaudeCodeMonitor {
        let monitor = ClaudeCodeMonitor()
        ingest(monitor, #"{"hook_event_name":"UserPromptSubmit","session_id":"weather","cwd":"/Users/me/Projects/weather-app"}"#, age: 200)
        ingest(monitor, #"{"hook_event_name":"PreToolUse","session_id":"weather","cwd":"/Users/me/Projects/weather-app","tool_name":"Edit"}"#, age: 5)
        return monitor
    }

    static func claudeWaiting() -> ClaudeCodeMonitor {
        let monitor = claudeWorking()
        ingest(monitor, #"{"hook_event_name":"UserPromptSubmit","session_id":"api","cwd":"/Users/me/Projects/orders-api"}"#, age: 400)
        ingest(monitor, #"{"hook_event_name":"Notification","session_id":"api","cwd":"/Users/me/Projects/orders-api","message":"Claude needs your permission to use Bash"}"#, age: 70)
        return monitor
    }

    static func claudeSessions() -> ClaudeCodeMonitor {
        let monitor = claudeWaiting()
        let workflow = #"{"run_id":"release","workflow":"Release","project":"recipes","repository_path":"/Users/me/Projects/recipes","status":"running","step":"Tests","step_index":2,"step_count":4}"#
        monitor.ingestWorkflow(Data(workflow.utf8), at: Date().addingTimeInterval(-190))
        return monitor
    }

    static func claudePermission(command: String, timeout: Duration) -> ClaudeCodeMonitor {
        claudePermission(tool: "Bash", input: ["command": command], timeout: timeout)
    }

    static func claudePermission(tool: String, input: [String: Any], timeout: Duration = .seconds(60)) -> ClaudeCodeMonitor {
        let monitor = ClaudeCodeMonitor()
        monitor.permissionTimeout = timeout
        let payload: [String: Any] = [
            "hook_event_name": "PermissionRequest",
            "session_id": "weather",
            "cwd": "/Users/me/Projects/weather-app",
            "tool_name": tool,
            "tool_input": input,
        ]
        monitor.requestPermission((try? JSONSerialization.data(withJSONObject: payload)) ?? Data(), hostHeader: terminal) { _ in }
        return monitor
    }

    static func pullRequests() -> [PullRequestSummary] {
        func pullRequest(_ number: Int, _ title: String, role: PullRequestRole, ci: CIState, approved: Bool, age: TimeInterval) -> PullRequestSummary {
            PullRequestSummary(
                number: number,
                title: title,
                repository: "island",
                url: URL(string: "https://github.com/acme/island/pull/\(number)")!,
                updatedAt: Date().addingTimeInterval(-age),
                role: role,
                ciState: ci,
                isApproved: approved
            )
        }
        return [
            pullRequest(42, "Add dark mode to the settings window", role: .authored, ci: .failing, approved: false, age: 600),
            pullRequest(41, "Cache album artwork on disk", role: .reviewRequested(author: "camille"), ci: .passing, approved: false, age: 3600),
            pullRequest(39, "Show charging in the island", role: .authored, ci: .passing, approved: true, age: 7200),
        ]
    }

    static func alert(_ kind: ClaudeCodeAlert.Kind, project: String, message: String) -> IslandAlert {
        IslandAlert(claudeCodeAlert: ClaudeCodeAlert(kind: kind, projectName: project, message: message, hostBundleIdentifier: terminal))
    }

    static func finishedAlert() -> IslandAlert {
        alert(.finished, project: "weather-app", message: "Added hourly forecasts to the widget and covered the new parser with tests. All 48 tests pass.")
    }

    static func alerts() -> [IslandAlert] {
        func gitHub(_ kind: GitHubAlert.Kind, _ title: String, number: Int) -> IslandAlert {
            IslandAlert(gitHubAlert: GitHubAlert(
                kind: kind,
                repository: "island",
                pullRequestTitle: title,
                url: URL(string: "https://github.com/acme/island/pull/\(number)")!
            ))
        }
        return [
            finishedAlert().backdated(by: 20),
            gitHub(.ciFailed, "Add dark mode to the settings window", number: 42).backdated(by: 10 * 60 + 5),
            gitHub(.reviewRequested, "Cache album artwork on disk", number: 41).backdated(by: 19 * 60 + 5),
        ]
    }

    static func emptyShelf() -> ShelfStore {
        let directory = folder.appending(path: "Empty Archives", directoryHint: .isDirectory)
        return ShelfStore(defaults: defaults(), archiveDirectory: directory)
    }

    static func shelf() -> ShelfStore {
        let files = folder.appending(path: "Shelf \(suiteNames.count)", directoryHint: .isDirectory)
        try? FileManager.default.createDirectory(at: files, withIntermediateDirectories: true)
        let clock = Clock()
        let store = ShelfStore(
            defaults: defaults(),
            archiveDirectory: files.appending(path: "Archives", directoryHint: .isDirectory)
        ) { clock.date }
        let stacks: [(files: [(String, Int)], age: TimeInterval)] = [
            ([("Release notes.txt", 180_000), ("Changelog.md", 180_000), ("Roadmap.pdf", 180_000)], 2 * 3600 + 60),
            ([("Hero shot.png", 274_000)], 25 * 60 + 5),
            ([("Pitch deck.pdf", 180_000), ("Speaker notes.md", 180_000)], 3 * 60 + 5),
        ]
        for stack in stacks {
            let urls = stack.files.map { name, size in
                let url = files.appending(path: name)
                FileManager.default.createFile(atPath: url.path, contents: Data(count: size))
                return url
            }
            clock.date = Date().addingTimeInterval(-stack.age)
            store.add(urls)
        }
        return store
    }

    /// A settings file with the event hooks installed and the permission hook missing.
    static func hookSettings() -> URL {
        let url = folder.appending(path: "claude-settings.json")
        let hooks = Dictionary(uniqueKeysWithValues: ClaudeCodeHooks.events.map { event in
            (event, [["matcher": "*", "hooks": [["type": "command", "command": ClaudeCodeHooks.command]]]])
        })
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try? JSONSerialization.data(withJSONObject: ["hooks": hooks]).write(to: url)
        return url
    }

    private static func artwork() -> NSImage {
        func color(_ hex: Int) -> NSColor {
            NSColor(srgbRed: CGFloat(hex >> 16 & 0xFF) / 255, green: CGFloat(hex >> 8 & 0xFF) / 255, blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        }
        return NSImage(size: NSSize(width: 600, height: 600), flipped: true) { rect in
            NSGradient(colors: [color(0xFF9E3D), color(0xFF4F7E), color(0x6D35C9)], atLocations: [0, 0.52, 1], colorSpace: .sRGB)?
                .draw(in: rect, angle: 70)
            color(0xFFE08C).setFill()
            NSBezierPath(ovalIn: NSRect(x: 186, y: 138, width: 228, height: 228)).fill()
            color(0x3A1650).setFill()
            for index in 0..<5 {
                NSBezierPath(rect: NSRect(x: 0, y: CGFloat(396 + index * 42), width: 600, height: 18 - CGFloat(index) * 2.7)).fill()
            }
            return true
        }
    }
}
#endif
