import AppKit
import AccessoryBattery
import AppleMusic
import AudioOutput
import ClaudeCode
import FileShelf
import GitHub
import LoopbackReceiver
import MediaKeys
import NotchPanel
import Observation
import PowerSource
import SelfUpdate
import os

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private struct GitHubPolling: Equatable {
        let isEnabled: Bool
        let refreshSeconds: Int
    }

    private let logger = Logger(subsystem: "com.tguillain.Island", category: "AppDelegate")
    private let settings = IslandSettings()
    private let player = AppleMusicPlayer()
    private let audioOutput = AudioOutputController()
    private let claudeCode = ClaudeCodeMonitor()
    private let gitHub = GitHubMonitor()
    private let shelf = ShelfStore()
    private let launchAtLogin = LaunchAtLogin()
    private let accessibility = AccessibilityAccess()
    private let powerSource = PowerSourceMonitor()
    private let alertHistory = AlertHistory()
    private let keyboardNavigation = KeyboardNavigation()
    private let accessoryBatteries = AccessoryBatteryReader()
    private let updater: SelfUpdater? = UpdateSource.makeUpdater()
    private lazy var levelKeyTap = MediaKeyTap { [weak self] press in
        self?.levelKeyHandler.handle(press) ?? false
    }
    private lazy var levelKeyHandler = LevelKeyHandler(audioOutput: audioOutput) { [weak self] level in
        self?.model?.show(level)
    }
    private lazy var hookReceiver = LoopbackHTTPReceiver(port: ClaudeCodeHooks.port) { [claudeCode] request, responder in
        let host = request.header(ClaudeCodeHooks.hostHeaderName)
        switch (request.method, request.path) {
        case ("POST", ClaudeCodeHooks.eventsPath):
            claudeCode.ingest(request.body, hostHeader: host)
            responder.respondNoContent()
        case ("POST", ClaudeCodeHooks.koboWorkflowPath):
            claudeCode.ingestWorkflow(request.body)
            responder.respondNoContent()
        case ("POST", ClaudeCodeHooks.permissionPath):
            claudeCode.requestPermission(request.body, hostHeader: host) { response in
                if let response {
                    responder.respondJSON(response)
                } else {
                    responder.respondNoContent()
                }
            }
        default:
            responder.respondNoContent()
        }
    }
    private lazy var settingsWindow = SettingsWindowController(
        tabs: SettingsTabs.make(
            settings: settings,
            launchAtLogin: launchAtLogin,
            accessibility: accessibility,
            updater: updater,
            gitHub: gitHub,
            shelf: shelf
        )
    )
    private var appliedGitHubPolling: GitHubPolling?
    private var appliedScreenSelection: ScreenSelection?
    private var fileDragMonitor: FileDragMonitor?
    private var model: IslandModel?
    private var panel: NotchPanelWindow?
    private var pointerTracker: PointerTracker?
    private var swipeMonitor: ScrollSwipeMonitor?
    private var screenObserver: NSObjectProtocol?

    func applicationDidFinishLaunching(_ notification: Notification) {
        if let directory = ReadmeScreenshots.outputDirectory(from: CommandLine.arguments) {
            Task {
                await ReadmeScreenshots.render(to: directory)
                NSApplication.shared.terminate(nil)
            }
            return
        }
        launchAtLogin.enableOnFirstLaunch()
        player.start()
        audioOutput.start()
        audioOutput.onDeviceConnected = { [weak self] device in
            self?.announce(device)
        }
        audioOutput.onVolumeChange = { [weak self] volume in
            guard let self, self.settings.showsLevels else {
                return
            }
            self.model?.show(LevelHUD(volume: volume))
        }
        powerSource.onEvent = { [weak self] event in
            guard let self, self.settings.showsBattery else {
                return
            }
            self.model?.show(event)
        }
        powerSource.start()
        updater?.onQuitRequested = {
            NSApplication.shared.terminate(nil)
        }
        updater?.onUpdateFound = { [weak self] update in
            self?.model?.present(IslandAlert(update: update))
        }
        shelf.startExpiryTimer()
        applySettings()
        startFileDragMonitor()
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
        audioOutput.stop()
        gitHub.stop()
        fileDragMonitor?.stop()
        levelKeyTap.stop()
        powerSource.stop()
        hookReceiver.stop()
        tearDownIsland()
    }

    private func applySettings() {
        withObservationTracking {
            player.findsMissingArtwork = settings.findsMissingArtwork
            shelf.retention = settings.shelfRetention
            claudeCode.answersPermissions = settings.showsClaudeCode && settings.answersPermissions
            claudeCode.permissionTimeout = .seconds(settings.permissionTimeoutSeconds)
            applyGitHubPolling(GitHubPolling(isEnabled: settings.showsGitHub, refreshSeconds: settings.gitHubRefreshSeconds))
            applyScreenSelection(settings.screenSelection)
            applyUpdateChecks(settings.checksForUpdates)
            keyboardNavigation.setToggle(settings.keyboardShortcut.hotKey)
            applyLevelKeys(showsLevels: settings.showsLevels, isAccessGranted: accessibility.isGranted)
        } onChange: { [weak self] in
            Task { @MainActor in
                self?.applySettings()
            }
        }
    }

    private func applyGitHubPolling(_ polling: GitHubPolling) {
        guard polling != appliedGitHubPolling else {
            return
        }
        appliedGitHubPolling = polling
        gitHub.refreshInterval = .seconds(polling.refreshSeconds)
        if polling.isEnabled {
            gitHub.start()
        } else {
            gitHub.stop()
        }
    }

    private func applyScreenSelection(_ selection: ScreenSelection) {
        guard selection != appliedScreenSelection else {
            return
        }
        let isInitialSelection = appliedScreenSelection == nil
        appliedScreenSelection = selection
        if !isInitialSelection {
            installIsland()
        }
    }

    private func announce(_ device: AudioOutputDevice) {
        guard settings.showsAccessories, device.transport == .bluetooth else {
            return
        }
        Task { [weak self, accessoryBatteries] in
            var battery: AccessoryBattery?
            for attempt in 0..<4 {
                if attempt > 0 {
                    try? await Task.sleep(for: .seconds(1.5))
                }
                battery = await accessoryBatteries.battery(named: device.name)
                if battery != nil {
                    break
                }
            }
            self?.model?.show(AccessoryNotice(device: device, battery: battery))
        }
    }

    private func applyUpdateChecks(_ isEnabled: Bool) {
        if isEnabled {
            updater?.startChecking(every: .seconds(6 * 60 * 60), after: .seconds(30))
        } else {
            updater?.stopChecking()
        }
    }

    private func applyLevelKeys(showsLevels: Bool, isAccessGranted: Bool) {
        guard showsLevels else {
            levelKeyTap.stop()
            accessibility.stopWatching()
            return
        }
        guard isAccessGranted else {
            accessibility.startWatching()
            return
        }
        if !levelKeyTap.start() {
            logger.error("Media key tap could not start")
        }
    }

    private func startFileDragMonitor() {
        let monitor = FileDragMonitor { [weak self] in
            self?.model?.beginFileDrag()
        } onEnd: { [weak self] in
            self?.model?.endFileDrag()
        }
        monitor.start()
        fileDragMonitor = monitor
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
        guard let screen = NSScreen.screen(for: settings.screenSelection) else {
            return
        }
        let model = IslandModel(
            geometry: NotchGeometry(screen: screen),
            player: player,
            audioOutput: audioOutput,
            claudeCode: claudeCode,
            gitHub: gitHub,
            shelf: shelf,
            settings: settings,
            updater: updater,
            alertHistory: alertHistory
        )
        let updater = updater
        let panel = NotchPanelWindow(frame: model.canvasFrame) {
            IslandView(model: model, updater: updater) { [weak self] in
                self?.settingsWindow.show()
            }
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
        keyboardNavigation.model = model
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
        keyboardNavigation.model = nil
    }
}
