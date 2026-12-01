import AppKit
import AppleMusic
import ClaudeCode
import GitHub
import LoopbackReceiver
import NotchPanel
import os

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    static let hookPort: UInt16 = 47823
    static let claudeCodeEventsPath = "/claude-code/events"

    private let logger = Logger(subsystem: "com.tguillain.Island", category: "AppDelegate")
    private let player = AppleMusicPlayer()
    private let claudeCode = ClaudeCodeMonitor()
    private let gitHub = GitHubMonitor()
    private let launchAtLogin = LaunchAtLogin()
    private lazy var hookReceiver = LoopbackHTTPReceiver(port: Self.hookPort) { [claudeCode] request in
        guard request.method == "POST", request.path == Self.claudeCodeEventsPath else {
            return
        }
        claudeCode.ingest(request.body)
    }
    private var model: IslandModel?
    private var panel: NotchPanelWindow?
    private var pointerTracker: PointerTracker?
    private var swipeMonitor: ScrollSwipeMonitor?
    private var screenObserver: NSObjectProtocol?

    func applicationDidFinishLaunching(_ notification: Notification) {
        launchAtLogin.enableOnFirstLaunch()
        player.start()
        gitHub.start()
        startHookReceiver()
        installIsland()
        screenObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.installIsland() }
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        player.stop()
        gitHub.stop()
        hookReceiver.stop()
        tearDownIsland()
    }

    private func startHookReceiver() {
        do {
            try hookReceiver.start()
        } catch {
            logger.error("Claude Code hook receiver failed to start: \(error.localizedDescription, privacy: .public)")
        }
    }

    private func installIsland() {
        tearDownIsland()
        guard let screen = NSScreen.screens.first(where: { $0.safeAreaInsets.top > 0 }) ?? NSScreen.main else {
            return
        }
        let model = IslandModel(geometry: NotchGeometry(screen: screen), player: player, claudeCode: claudeCode, gitHub: gitHub)
        let panel = NotchPanelWindow(frame: model.canvasFrame) { [launchAtLogin] in
            IslandView(model: model, launchAtLogin: launchAtLogin)
        }
        let pointerTracker = PointerTracker(hitRect: { model.hitRect }) { [weak panel] isInside in
            panel?.ignoresMouseEvents = !isInside
            model.pointerChanged(isInside: isInside)
        }
        let swipeMonitor = ScrollSwipeMonitor(isEnabled: { model.isExpanded }) { direction in
            model.swipe(direction)
        }
        claudeCode.onAlert = { alert in
            model.present(IslandAlert(claudeCodeAlert: alert))
        }
        gitHub.onAlert = { alert in
            model.present(IslandAlert(gitHubAlert: alert))
        }

        panel.orderFrontRegardless()
        pointerTracker.start()
        swipeMonitor.start()

        self.model = model
        self.panel = panel
        self.pointerTracker = pointerTracker
        self.swipeMonitor = swipeMonitor
    }

    private func tearDownIsland() {
        pointerTracker?.stop()
        swipeMonitor?.stop()
        panel?.close()
        claudeCode.onAlert = nil
        gitHub.onAlert = nil
        pointerTracker = nil
        swipeMonitor = nil
        panel = nil
        model = nil
    }
}
