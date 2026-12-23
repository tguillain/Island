#if DEBUG
import AccessoryBattery
import AppKit
import AudioOutput
import ClaudeCode
import FileShelf
import MediaKeys
import PowerSource
import SelfUpdate
import SwiftUI

/// Every screen of the design boards, in the same layout and at the same pixel size, followed by
/// the states the boards do not draw.
@MainActor
enum DesignScreenshots {
    private struct Tile {
        let caption: String
        let model: IslandModel
    }

    private struct NoUpdate: UpdateChannel {
        func latestUpdate() async throws -> AvailableUpdate? { nil }
        func install(_ update: AvailableUpdate, logFile: URL) async throws -> InstallOutcome { .needsQuit }
    }

    private static let screen = CGSize(width: 1512, height: 982)
    private static let testCommand = "npm run test -- --coverage --reporter=json && node scripts/upload-report.mjs coverage/"

    static func render(to directory: URL) async {
        await renderScreens(to: directory)
        await renderBoards(to: directory)
        await renderStates(to: directory.appending(path: "states", directoryHint: .isDirectory))
        await renderSettings(to: directory)
    }

    private static func renderScreens(to directory: URL) async {
        let data = SampleData.self
        let main = data.open(data.model(player: data.player()), on: .music)
        main.showUnseen([.claudeCode])
        let sessions = data.open(data.model(claudeCode: data.claudeSessions()), on: .claudeCode)
        sessions.showUnseen([.alerts])
        await screenshot(main, to: directory.appending(path: "Main.png"))
        await screenshot(sessions, to: directory.appending(path: "ClaudeCode.png"))
        let permission = data.model(claudeCode: data.claudePermission(command: testCommand, timeout: .milliseconds(42_700)))
        await screenshot(permission, to: directory.appending(path: "Permission.png"))
    }

    private static func screenshot(_ model: IslandModel, to url: URL) async {
        await SampleRenderer.write(desktop(model, size: screen), size: screen, scale: 3, to: url)
    }

    private static func desktop(_ model: IslandModel, size: CGSize, showsMenu: Bool = false) -> some View {
        ZStack(alignment: .top) {
            LinearGradient(
                stops: [
                    .init(color: color(0x24506B), location: 0),
                    .init(color: color(0x4C7F97), location: 0.3),
                    .init(color: color(0xA9BDBB), location: 0.52),
                    .init(color: color(0xEBCBA6), location: 0.66),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: screen.height)
            .frame(height: size.height, alignment: .top)
            if showsMenu {
                HStack(spacing: 20) {
                    Text("Window")
                    Text("Help")
                    Spacer()
                    HStack(spacing: 16) {
                        Image(systemName: "wifi")
                        Image(systemName: "magnifyingglass")
                        Image(systemName: "switch.2")
                    }
                }
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.white)
                .padding(.leading, 21)
                .padding(.trailing, 18)
                .frame(height: 32)
            }
            IslandView(model: model, updater: nil) {}
            if model.geometry.hasNotch {
                Circle()
                    .fill(RadialGradient(colors: [color(0x2B3A5C), color(0x0B0C10)], center: .center, startRadius: 0, endRadius: 4))
                    .frame(width: 8, height: 8)
                    .padding(.top, 12)
            }
        }
        .frame(width: size.width, height: size.height, alignment: .top)
        .clipped()
    }

    private static func renderBoards(to directory: URL) async {
        await board(compactTiles(), rowHeights: [88, 88, 88, 88, 88], size: CGSize(width: 1608, height: 794), scale: 2, to: directory.appending(path: "Compact.png"))
        await board(pageTiles(), rowHeights: [212, 212, 144, 124], size: CGSize(width: 1608, height: 988), scale: 3, to: directory.appending(path: "Pages.png"))
    }

    private static func board(_ tiles: [Tile], rowHeights: [CGFloat], size: CGSize, scale: CGFloat, to url: URL) async {
        let view = VStack(alignment: .leading, spacing: 32) {
            ForEach(Array(rowHeights.enumerated()), id: \.offset) { row, height in
                HStack(spacing: 32) {
                    ForEach(Array(tiles[(row * 2)..<(row * 2 + 2)].enumerated()), id: \.offset) { _, tile in
                        VStack(alignment: .leading, spacing: 8) {
                            desktop(tile.model, size: CGSize(width: 740, height: height), showsMenu: true)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            Text(tile.caption)
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(color(0x3A3A3C))
                                .frame(height: 18)
                        }
                    }
                }
            }
        }
        .padding(48)
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .background(color(0xF2F2F4))
        await SampleRenderer.write(view, size: size, scale: scale, to: url)
    }

    private static func compactTiles() -> [Tile] {
        let data = SampleData.self
        let failing = Array(data.pullRequests().prefix(1))
        func level(_ hud: LevelHUD) -> IslandModel {
            let model = data.model()
            model.show(hud)
            return model
        }
        func battery(_ event: BatteryEvent) -> IslandModel {
            let model = data.model()
            model.show(event)
            return model
        }
        return [
            Tile(caption: "Nothing to report: the notch alone", model: data.model()),
            Tile(caption: "Music playing", model: data.model(player: data.player())),
            Tile(caption: "Claude Code working", model: data.model(claudeCode: data.claudeWorking())),
            Tile(caption: "Claude Code waiting for you", model: data.model(claudeCode: data.claudeWaiting())),
            Tile(caption: "Checks failed on a pull request", model: data.model(gitHub: .preview(pullRequests: failing))),
            Tile(
                caption: "Three activities: the urgent one attached, the others detached",
                model: data.model(player: data.player(), claudeCode: data.claudeWaiting(), gitHub: .preview(pullRequests: failing))
            ),
            Tile(caption: "Volume", model: level(LevelHUD(volume: VolumeState(level: 0.62, isMuted: false)))),
            Tile(caption: "Brightness", model: level(LevelHUD(brightness: 0.8))),
            Tile(caption: "Charging", model: battery(.pluggedIn(BatteryStatus(level: 0.47, isPluggedIn: true, isCharging: true, isCharged: false)))),
            Tile(caption: "Low battery", model: battery(.low(BatteryStatus(level: 0.10, isPluggedIn: false, isCharging: false, isCharged: false)))),
        ]
    }

    private static func pageTiles() -> [Tile] {
        let data = SampleData.self
        let drop = data.model(shelf: data.shelf())
        drop.beginFileDrag()
        drop.dropTargetChanged(.airDrop, isTargeted: true)
        let alert = data.model()
        alert.present(data.finishedAlert())
        let airPods = data.model()
        airPods.show(AccessoryNotice(
            device: AudioOutputDevice(id: 0, name: "AirPods Pro", transport: .bluetooth),
            battery: AccessoryBattery(name: "AirPods Pro", left: 82, right: 78, chargingCase: 64, main: nil)
        ))
        return [
            Tile(caption: "GitHub", model: data.open(data.model(gitHub: .preview(pullRequests: data.pullRequests())), on: .github)),
            Tile(caption: "Shelf", model: data.open(data.model(shelf: data.shelf()), on: .shelf)),
            Tile(caption: "Alerts", model: data.open(data.model(alerts: data.alerts()), on: .alerts)),
            Tile(caption: "Dragging files, AirDrop targeted", model: drop),
            Tile(caption: "GitHub not connected", model: data.open(data.model(gitHub: .preview(pullRequests: [], problem: .signedOut)), on: .github)),
            Tile(caption: "Nothing playing", model: data.open(data.model(), on: .music)),
            Tile(caption: "Alert: Claude Code finished", model: alert),
            Tile(caption: "Headphones connected", model: airPods),
        ]
    }

    private static func renderStates(to directory: URL) async {
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let data = SampleData.self
        let longCommand = (1...30).map { "echo \"step \($0) of the deployment script\" && ./scripts/deploy.sh --stage \($0)" }.joined(separator: "\n")
        let wide = CGSize(width: 240, height: 32)
        let slim = CGSize(width: 185, height: 24)
        // Built one at a time: a level or an alert leaves the island after a few seconds.
        let scenes: [(String, () -> IslandModel)] = [
            ("permission-long", { data.model(claudeCode: data.claudePermission(command: longCommand, timeout: .seconds(300))) }),
            ("permission-sandbox", {
                data.model(claudeCode: data.claudePermission(tool: "Bash", input: ["command": "make install", "dangerouslyDisableSandbox": true, "run_in_background": true]))
            }),
            ("permission-edit", {
                data.model(claudeCode: data.claudePermission(tool: "Edit", input: ["file_path": "src/widget/parser.ts", "old_string": "const hours = 6", "new_string": "const hours = 12"]))
            }),
            ("permission-mcp", {
                data.model(claudeCode: data.claudePermission(tool: "mcp__db__run", input: ["query": "DELETE FROM orders", "database": "production"]))
            }),
            ("permission-hidden-characters", {
                data.model(claudeCode: data.claudePermission(command: "echo \u{202E}txt.elif mr\u{202C} \u{1B}[8mhidden\u{200B}", timeout: .seconds(60)))
            }),
            ("permission-multiedit", {
                data.model(claudeCode: data.claudePermission(tool: "MultiEdit", input: [
                    "file_path": "a.ts",
                    "edits": [["old_string": "a", "new_string": "b\n— Edit 2 of 2 —"], ["old_string": "c", "new_string": "d"]],
                ]))
            }),
            ("permission-empty-command", { data.model(claudeCode: data.claudePermission(command: "", timeout: .seconds(60))) }),
            ("permission-blanks", {
                data.model(claudeCode: data.claudePermission(command: "rm\u{00A0}-rf\u{3000}build\u{2800}dist\u{2003}tmp", timeout: .seconds(60)))
            }),
            ("permission-crlf", {
                data.model(claudeCode: data.claudePermission(tool: "Write", input: ["file_path": "notes.txt", "content": "Prix\u{00A0}: 10\u{202F}€\r\nمی\u{200C}خواهم\r\n"]))
            }),
            ("permission-huge", {
                let content = String(repeating: "const hours = 12 // forecast widget parser\n", count: 2_000)
                return data.model(claudeCode: data.claudePermission(tool: "Write", input: ["file_path": "parser.ts", "content": content]))
            }),
            ("claude-code-empty", { data.open(data.model(), on: .claudeCode) }),
            ("github-empty", { data.open(data.model(), on: .github) }),
            ("shelf-empty", { data.open(data.model(), on: .shelf) }),
            ("alerts-empty", { data.open(data.model(), on: .alerts) }),
            ("volume-while-open", {
                let model = data.open(data.model(player: data.player()), on: .music)
                model.show(LevelHUD(volume: VolumeState(level: 0.62, isMuted: false)))
                return model
            }),
            ("alert-failed", {
                let model = data.model()
                model.present(data.alert(.failed, project: "recipes", message: "Release failed"))
                return model
            }),
            ("alert-waiting", {
                let model = data.model()
                model.present(data.alert(.needsInput, project: "orders-api", message: "Claude needs your permission to use Bash"))
                return model
            }),
            ("wide-notch-music", { data.open(data.model(notch: wide, player: data.player()), on: .music) }),
            ("wide-notch-compact", { data.model(notch: wide, player: data.player(), claudeCode: data.claudeWaiting()) }),
            ("no-notch-compact", { data.model(notch: slim, hasNotch: false, player: data.player()) }),
            ("no-notch-github", {
                data.open(data.model(notch: slim, hasNotch: false, gitHub: .preview(pullRequests: data.pullRequests())), on: .github)
            }),
        ]
        for (name, scene) in scenes {
            let size = CGSize(width: 740, height: 340)
            await SampleRenderer.write(desktop(scene(), size: size), size: size, scale: 2, to: directory.appending(path: "\(name).png"))
        }
        // Before the buttons of a new request open.
        let arriving = data.model(claudeCode: data.claudePermission(command: testCommand, timeout: .seconds(60)))
        let size = CGSize(width: 740, height: 340)
        await SampleRenderer.write(
            desktop(arriving, size: size),
            size: size,
            scale: 2,
            to: directory.appending(path: "permission-arriving.png"),
            after: .milliseconds(300)
        )
    }

    // MARK: - Settings

    private static func renderSettings(to directory: URL) async {
        NSApplication.shared.appearance = NSAppearance(named: .aqua)
        let settings = IslandSettings(defaults: SampleData.defaults())
        settings.openDelayMilliseconds = 150
        let updater = SelfUpdater(channel: NoUpdate())
        await updater.check()
        let controller = SettingsWindowController(tabs: SettingsTabs.make(
            settings: settings,
            launchAtLogin: LaunchAtLogin(sample: true),
            accessibility: AccessibilityAccess(),
            updater: updater,
            gitHub: .preview(pullRequests: SampleData.pullRequests()),
            shelf: SampleData.shelf(),
            hookSettingsURL: SampleData.hookSettings()
        ))
        let panes = directory.appending(path: "states", directoryHint: .isDirectory)
        let names = ["general", "pages", "alerts", "apple-music", "claude-code", "github", "shelf"]
        var images: [String: NSImage] = [:]
        for (index, name) in names.enumerated() {
            let number = controller.showSample(tab: index)
            try? await Task.sleep(for: .milliseconds(900))
            let url = panes.appending(path: "settings-\(name).png")
            capture(window: number, to: url)
            images[name] = NSImage(contentsOf: url)
        }
        guard let general = images["general"], let claudeCode = images["claude-code"] else {
            return
        }
        let compact = SampleData.model(player: SampleData.player())
        let board = ZStack(alignment: .topLeading) {
            desktop(compact, size: screen)
            Image(nsImage: general)
                .resizable()
                .frame(width: general.size.width, height: general.size.height)
                .shadow(color: .black.opacity(0.3), radius: 30, y: 24)
                .offset(x: 96, y: 124)
            Image(nsImage: claudeCode)
                .resizable()
                .frame(width: claudeCode.size.width, height: claudeCode.size.height)
                .shadow(color: .black.opacity(0.3), radius: 30, y: 24)
                .offset(x: 776, y: 124)
        }
        await SampleRenderer.write(board, size: screen, scale: 2, to: directory.appending(path: "Settings.png"))
    }

    /// Captures a window of this build only; needs the Screen Recording permission.
    private static func capture(window number: Int, to url: URL) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
        process.arguments = ["-x", "-o", "-l", "\(number)", url.path]
        try? process.run()
        process.waitUntilExit()
    }

    private static func color(_ hex: Int) -> Color {
        Color(red: Double(hex >> 16 & 0xFF) / 255, green: Double(hex >> 8 & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }
}
#endif
