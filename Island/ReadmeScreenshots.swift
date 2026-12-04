import AccessoryBattery
import AppKit
import AppleMusic
import AudioOutput
import ClaudeCode
import FileShelf
import GitHub
import NotchPanel
import PowerSource
import SwiftUI

@MainActor
enum ReadmeScreenshots {
    private final class SampleClock {
        var date = Date()
    }

    private struct Scene {
        let name: String
        let prepare: (IslandModel) -> Void
    }

    private static let argument = "--readme-screenshots"
    private static let suiteName = "com.tguillain.Island.readme-screenshots"
    private static let geometry = NotchGeometry(
        screenFrame: CGRect(x: 0, y: 0, width: 1512, height: 982),
        notchSize: CGSize(width: 185, height: 32)
    )
    private static let sceneWidth: CGFloat = 640
    private static let sceneMargin: CGFloat = 44
    private static let settleDelay: Duration = .milliseconds(900)

    static func outputDirectory(from arguments: [String]) -> URL? {
        guard let index = arguments.firstIndex(of: argument), arguments.indices.contains(index + 1) else {
            return nil
        }
        return URL(fileURLWithPath: arguments[index + 1], isDirectory: true)
    }

    static func render(to directory: URL) async {
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        for scene in scenes {
            let model = makeModel()
            scene.prepare(model)
            await snapshot(model, to: directory.appending(path: "\(scene.name).png"))
        }
        UserDefaults.standard.removePersistentDomain(forName: suiteName)
    }

    private static var scenes: [Scene] {
        [
            Scene(name: "music") { model in
                model.select(.music)
                model.pointerChanged(isInside: true)
            },
            Scene(name: "claude-code") { model in
                model.select(.claudeCode)
                model.pointerChanged(isInside: true)
            },
            Scene(name: "github") { model in
                model.select(.github)
                model.pointerChanged(isInside: true)
            },
            Scene(name: "shelf") { model in
                model.select(.shelf)
                model.pointerChanged(isInside: true)
            },
            Scene(name: "alerts") { model in
                for (index, alert) in sampleAlerts.enumerated().reversed() {
                    model.alertHistory.record(alert.backdated(by: TimeInterval(index * 9 * 60 + 40)))
                }
                model.select(.alerts)
                model.pointerChanged(isInside: true)
            },
            Scene(name: "alert") { model in
                model.present(sampleAlerts[0])
            },
            Scene(name: "permission") { model in
                let payload = #"{"hook_event_name":"PermissionRequest","session_id":"weather","cwd":"/Users/me/Projects/weather-app","tool_name":"Bash","tool_input":{"command":"npm run test -- --coverage"}}"#
                model.claudeCode.requestPermission(Data(payload.utf8), hostHeader: "com.apple.Terminal") { _ in }
            },
            Scene(name: "compact") { _ in },
            Scene(name: "volume") { model in
                model.show(LevelHUD(volume: VolumeState(level: 0.62, isMuted: false)))
            },
            Scene(name: "airpods") { model in
                model.show(AccessoryNotice(
                    device: AudioOutputDevice(id: 0, name: "AirPods Pro", transport: .bluetooth),
                    battery: AccessoryBattery(name: "AirPods Pro", left: 82, right: 78, chargingCase: 64, main: nil)
                ))
            },
            Scene(name: "charging") { model in
                model.show(BatteryEvent.pluggedIn(BatteryStatus(level: 0.47, isPluggedIn: true, isCharging: true, isCharged: false)))
            },
        ]
    }

    private static var sampleAlerts: [IslandAlert] {
        [
            IslandAlert(claudeCodeAlert: ClaudeCodeAlert(
                kind: .finished,
                projectName: "weather-app",
                message: "Added hourly forecasts to the widget and covered the new parser with tests. All 48 tests pass.",
                hostBundleIdentifier: "com.apple.Terminal"
            )),
            IslandAlert(gitHubAlert: GitHubAlert(
                kind: .ciFailed,
                repository: "island",
                pullRequestTitle: "Add dark mode to the settings window",
                url: URL(string: "https://github.com/acme/island/pull/42")!
            )),
            IslandAlert(gitHubAlert: GitHubAlert(
                kind: .reviewRequested,
                repository: "island",
                pullRequestTitle: "Cache album artwork on disk",
                url: URL(string: "https://github.com/acme/island/pull/41")!
            )),
            IslandAlert(claudeCodeAlert: ClaudeCodeAlert(
                kind: .needsInput,
                projectName: "portfolio",
                message: "Claude needs your permission to use Bash",
                hostBundleIdentifier: "com.microsoft.VSCode"
            )),
        ]
    }

    private static func makeModel() -> IslandModel {
        let defaults = UserDefaults(suiteName: suiteName) ?? .standard
        defaults.removePersistentDomain(forName: suiteName)
        let settings = IslandSettings(defaults: defaults)
        settings.hapticFeedback = false
        return IslandModel(
            geometry: geometry,
            player: samplePlayer(),
            audioOutput: AudioOutputController(),
            claudeCode: sampleClaudeCode(),
            gitHub: sampleGitHub(),
            shelf: sampleShelf(defaults: defaults),
            settings: settings,
            updater: nil,
            alertHistory: AlertHistory(defaults: defaults)
        )
    }

    private static func samplePlayer() -> AppleMusicPlayer {
        .preview(
            track: Track(title: "Midnight Drive", artist: "Neon Harbor", album: "Coastline", duration: 214),
            artwork: sampleArtwork(),
            position: 83,
            isFavorite: true,
            isShuffled: true,
            repeatMode: .off
        )
    }

    private static func sampleClaudeCode() -> ClaudeCodeMonitor {
        let monitor = ClaudeCodeMonitor()
        let now = Date()
        let events: [(String, String, TimeInterval)] = [
            (#"{"hook_event_name":"UserPromptSubmit","session_id":"portfolio","cwd":"/Users/me/Projects/portfolio"}"#, "com.apple.Terminal", 1500),
            (#"{"hook_event_name":"Stop","session_id":"portfolio","cwd":"/Users/me/Projects/portfolio"}"#, "com.apple.Terminal", 1200),
            (#"{"hook_event_name":"UserPromptSubmit","session_id":"api","cwd":"/Users/me/Projects/orders-api"}"#, "com.microsoft.VSCode", 400),
            (#"{"hook_event_name":"Notification","session_id":"api","cwd":"/Users/me/Projects/orders-api","message":"Claude needs your permission to use Bash"}"#, "com.microsoft.VSCode", 60),
            (#"{"hook_event_name":"UserPromptSubmit","session_id":"weather","cwd":"/Users/me/Projects/weather-app"}"#, "com.apple.Terminal", 200),
            (#"{"hook_event_name":"PreToolUse","session_id":"weather","cwd":"/Users/me/Projects/weather-app","tool_name":"Edit"}"#, "com.apple.Terminal", 5),
        ]
        for (payload, host, age) in events {
            monitor.ingest(Data(payload.utf8), hostHeader: host, at: now.addingTimeInterval(-age))
        }
        return monitor
    }

    private static func sampleGitHub() -> GitHubMonitor {
        let now = Date()
        func pullRequest(_ number: Int, _ title: String, role: PullRequestRole, ci: CIState, approved: Bool, age: TimeInterval) -> PullRequestSummary {
            PullRequestSummary(
                number: number,
                title: title,
                repository: "island",
                url: URL(string: "https://github.com/acme/island/pull/\(number)")!,
                updatedAt: now.addingTimeInterval(-age),
                role: role,
                ciState: ci,
                isApproved: approved
            )
        }
        return .preview(pullRequests: [
            pullRequest(42, "Add dark mode to the settings window", role: .authored, ci: .failing, approved: false, age: 600),
            pullRequest(41, "Cache album artwork on disk", role: .reviewRequested(author: "camille"), ci: .passing, approved: false, age: 3600),
            pullRequest(39, "Show charging in the island", role: .authored, ci: .passing, approved: true, age: 7200),
        ])
    }

    private static func sampleShelf(defaults: UserDefaults) -> ShelfStore {
        let folder = FileManager.default.temporaryDirectory.appending(path: "IslandReadmeShelf", directoryHint: .isDirectory)
        try? FileManager.default.removeItem(at: folder)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let clock = SampleClock()
        let store = ShelfStore(
            defaults: defaults,
            archiveDirectory: folder.appending(path: "Archives", directoryHint: .isDirectory)
        ) { clock.date }
        let artwork = sampleArtwork()
        let artworkPNG = artwork.tiffRepresentation
            .flatMap(NSBitmapImageRep.init(data:))?
            .representation(using: .png, properties: [:]) ?? Data()
        let stacks: [(names: [String], age: TimeInterval)] = [
            (["Release notes.txt", "Changelog.md", "Roadmap.pdf"], 2 * 3600),
            (["Hero shot.png"], 25 * 60),
            (["Pitch deck.pdf", "Speaker notes.md"], 3 * 60),
        ]
        for stack in stacks {
            let urls = stack.names.map { folder.appending(path: $0) }
            for url in urls {
                let contents = url.pathExtension == "png" ? artworkPNG : Data(count: 180_000)
                FileManager.default.createFile(atPath: url.path, contents: contents)
            }
            clock.date = Date().addingTimeInterval(-stack.age)
            store.add(urls)
        }
        return store
    }

    private static func sampleArtwork() -> NSImage {
        NSImage(size: NSSize(width: 600, height: 600), flipped: false) { rect in
            let gradient = NSGradient(colors: [
                NSColor(red: 1.0, green: 0.62, blue: 0.24, alpha: 1),
                NSColor(red: 1.0, green: 0.24, blue: 0.5, alpha: 1),
                NSColor(red: 0.45, green: 0.2, blue: 0.9, alpha: 1),
            ])
            gradient?.draw(in: rect, angle: -70)
            NSColor(red: 1.0, green: 0.88, blue: 0.55, alpha: 0.95).setFill()
            NSBezierPath(ovalIn: NSRect(x: 190, y: 250, width: 220, height: 220)).fill()
            NSColor(red: 0.18, green: 0.08, blue: 0.35, alpha: 0.85).setFill()
            for index in 0..<5 {
                let y = CGFloat(70 + index * 34)
                NSBezierPath(rect: NSRect(x: 0, y: y, width: 600, height: CGFloat(14 - index * 2))).fill()
            }
            return true
        }
    }

    private static func snapshot(_ model: IslandModel, to url: URL) async {
        let size = CGSize(width: sceneWidth, height: model.islandSize.height + sceneMargin)
        let scene = ZStack(alignment: .top) {
            LinearGradient(
                colors: [Color(red: 0.30, green: 0.44, blue: 1.0), Color(red: 0.62, green: 0.31, blue: 0.92)],
                startPoint: .top,
                endPoint: .bottom
            )
            IslandView(model: model, updater: nil) {}
        }
        .frame(width: size.width, height: size.height)
        let hostingView = NSHostingView(rootView: scene)
        hostingView.frame = CGRect(origin: .zero, size: size)
        let window = NSWindow(
            contentRect: CGRect(origin: CGPoint(x: -10_000, y: -10_000), size: size),
            styleMask: .borderless,
            backing: .buffered,
            defer: false
        )
        window.contentView = hostingView
        window.orderFrontRegardless()
        try? await Task.sleep(for: settleDelay)
        guard let bitmap = hostingView.bitmapImageRepForCachingDisplay(in: hostingView.bounds) else {
            return
        }
        hostingView.cacheDisplay(in: hostingView.bounds, to: bitmap)
        try? bitmap.representation(using: .png, properties: [:])?.write(to: url)
        window.orderOut(nil)
    }
}
