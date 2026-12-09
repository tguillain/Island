import AppKit
import AppleMusic
import AudioOutput
import ClaudeCode
import FileShelf
import GitHub
import NotchPanel
import PowerSource
import SelfUpdate
import Observation

enum IslandPresentation: Equatable {
    case compact
    case alert(IslandAlert)
    case permission(PermissionPrompt)
    case fileDrop
    case level(LevelHUD)
    case battery(BatteryEvent)
    case accessory(AccessoryNotice)
    case expanded
}

@MainActor
@Observable
final class IslandModel {
    static let compactEarWidth: CGFloat = 44
    static let compactEarWidthPerExtraItem: CGFloat = 22
    static let widestCompactEarWidth: CGFloat = compactEarWidth + 3 * compactEarWidthPerExtraItem
    static let expandedWidth: CGFloat = 400
    static let expandedContentHeight: CGFloat = 150
    static let alertContentHeight: CGFloat = 58
    static let alertExtraLineHeight: CGFloat = 15
    static let permissionContentHeight: CGFloat = 104
    static let fileDropContentHeight: CGFloat = 112
    static let levelEarWidth: CGFloat = 84
    static let collapseDelay: Duration = .milliseconds(250)
    static let levelDisplayDuration: Duration = .milliseconds(1500)
    static let batteryEarWidth: CGFloat = 104
    static let batteryDisplayDuration: Duration = .seconds(3)
    static let accessoryContentHeight: CGFloat = 70
    static let accessoryDisplayDuration: Duration = .seconds(4)

    let geometry: NotchGeometry
    let player: AppleMusicPlayer
    let audioOutput: AudioOutputController
    let claudeCode: ClaudeCodeMonitor
    let gitHub: GitHubMonitor
    let shelf: ShelfStore
    let settings: IslandSettings
    let updater: SelfUpdater?
    let alertHistory: AlertHistory
    let haptics: HapticFeedback
    private(set) var isExpanded = false
    private(set) var isArtworkEnlarged = false
    private(set) var isFileDragActive = false
    private(set) var targetedDropAction: ShelfDropAction?
    private var selectedPage: IslandPage = .music
    private(set) var alert: IslandAlert?
    private var isHoldingAlert = false
    private(set) var level: LevelHUD?
    private(set) var batteryEvent: BatteryEvent?
    private(set) var accessoryNotice: AccessoryNotice?
    private(set) var unseenPages: Set<IslandPage> = []
    @ObservationIgnored private var hoverTask: Task<Void, Never>?
    @ObservationIgnored private var alertTask: Task<Void, Never>?
    @ObservationIgnored private var levelTask: Task<Void, Never>?
    @ObservationIgnored private var batteryTask: Task<Void, Never>?
    @ObservationIgnored private var accessoryTask: Task<Void, Never>?

    init(
        geometry: NotchGeometry,
        player: AppleMusicPlayer,
        audioOutput: AudioOutputController,
        claudeCode: ClaudeCodeMonitor,
        gitHub: GitHubMonitor,
        shelf: ShelfStore,
        settings: IslandSettings,
        updater: SelfUpdater?,
        alertHistory: AlertHistory
    ) {
        self.geometry = geometry
        self.player = player
        self.audioOutput = audioOutput
        self.claudeCode = claudeCode
        self.gitHub = gitHub
        self.shelf = shelf
        self.settings = settings
        self.updater = updater
        self.alertHistory = alertHistory
        self.haptics = HapticFeedback(settings: settings)
    }

    var pages: [IslandPage] {
        settings.enabledPages
    }

    var page: IslandPage {
        pages.contains(selectedPage) ? selectedPage : pages.first ?? selectedPage
    }

    var presentation: IslandPresentation {
        if settings.showsClaudeCode, let prompt = claudeCode.pendingPermissions.first {
            return .permission(prompt)
        }
        if isFileDragActive {
            return .fileDrop
        }
        if isExpanded {
            return .expanded
        }
        if let level {
            return .level(level)
        }
        if let batteryEvent {
            return .battery(batteryEvent)
        }
        if let accessoryNotice {
            return .accessory(accessoryNotice)
        }
        if let alert {
            return .alert(alert)
        }
        return .compact
    }

    var showsMusicActivity: Bool {
        settings.showsAppleMusic && player.hasActivity
    }

    var showsClaudeCodeActivity: Bool {
        settings.showsClaudeCode && claudeCode.headline != nil
    }

    var showsGitHubActivity: Bool {
        settings.showsGitHub && gitHub.headline != nil
    }

    var showsShelfActivity: Bool {
        settings.showsShelf && !shelf.stacks.isEmpty
    }

    var showsCompactActivity: Bool {
        compactTrailingItemCount > 0
    }

    var compactTrailingItemCount: Int {
        [showsMusicActivity, showsClaudeCodeActivity, showsGitHubActivity, showsShelfActivity].filter { $0 }.count
    }

    var compactEarWidth: CGFloat {
        Self.compactEarWidth + CGFloat(max(compactTrailingItemCount - 1, 0)) * Self.compactEarWidthPerExtraItem
    }

    var islandSize: CGSize {
        let notch = geometry.notchSize
        let wideWidth = max(Self.expandedWidth, notch.width + 2 * Self.widestCompactEarWidth)
        switch presentation {
        case .expanded:
            return CGSize(width: wideWidth, height: notch.height + Self.expandedContentHeight + expandedExtraHeight)
        case .alert(let alert):
            let extraLines = CGFloat(alert.messageLineCount - 1)
            return CGSize(width: wideWidth, height: notch.height + Self.alertContentHeight + extraLines * Self.alertExtraLineHeight)
        case .permission:
            return CGSize(width: wideWidth, height: notch.height + Self.permissionContentHeight)
        case .fileDrop:
            return CGSize(width: wideWidth, height: notch.height + Self.fileDropContentHeight)
        case .level:
            return CGSize(width: notch.width + 2 * Self.levelEarWidth, height: notch.height)
        case .battery:
            return CGSize(width: notch.width + 2 * Self.batteryEarWidth, height: notch.height)
        case .accessory:
            return CGSize(width: wideWidth, height: notch.height + Self.accessoryContentHeight)
        case .compact where showsCompactActivity:
            return CGSize(width: notch.width + 2 * compactEarWidth, height: notch.height)
        case .compact:
            return notch
        }
    }

    private var expandedExtraHeight: CGFloat {
        isArtworkEnlarged && page == .music ? ArtworkMetrics.enlargedExtraHeight : 0
    }

    var earWidth: CGFloat {
        (islandSize.width - geometry.notchSize.width) / 2
    }

    var hitRect: CGRect {
        geometry.topCenteredRect(size: islandSize)
    }

    var canvasFrame: CGRect {
        let width = max(Self.expandedWidth, geometry.notchSize.width + 2 * Self.widestCompactEarWidth) + 80
        let height = geometry.notchSize.height + Self.expandedContentHeight + ArtworkMetrics.enlargedExtraHeight + 40
        return geometry.topCenteredRect(size: CGSize(width: width, height: height))
    }

    func pointerChanged(isInside: Bool) {
        hoverTask?.cancel()
        let delay = isInside ? Duration.milliseconds(Int(settings.openDelayMilliseconds)) : Self.collapseDelay
        guard delay > .zero else {
            setExpanded(isInside)
            return
        }
        hoverTask = Task { [weak self] in
            try? await Task.sleep(for: delay)
            guard !Task.isCancelled else {
                return
            }
            self?.setExpanded(isInside)
        }
    }

    func openFromKeyboard() {
        hoverTask?.cancel()
        let alertPage = alert?.page
        alert = nil
        isHoldingAlert = false
        setExpanded(true)
        if let alertPage {
            select(alertPage)
        }
    }

    func collapse() {
        hoverTask?.cancel()
        setExpanded(false)
    }

    func openLatestAlert() {
        guard let latest = alertHistory.alerts.first else {
            return
        }
        collapse()
        open(latest)
    }

    func swipe(_ direction: SwipeDirection) {
        guard isExpanded else {
            return
        }
        select(page.moved(direction, within: pages))
    }

    func select(_ page: IslandPage) {
        if page != self.page {
            haptics.pageChanged()
        }
        selectedPage = page
        unseenPages.remove(page)
    }

    func beginFileDrag() {
        guard settings.showsShelf, !isFileDragActive else {
            return
        }
        isFileDragActive = true
        haptics.islandOpened()
    }

    func endFileDrag() {
        isFileDragActive = false
        targetedDropAction = nil
    }

    func dropTargetChanged(_ action: ShelfDropAction, isTargeted: Bool) {
        if isTargeted {
            if targetedDropAction != action {
                haptics.pageChanged()
            }
            targetedDropAction = action
        } else if targetedDropAction == action {
            targetedDropAction = nil
        }
    }

    func dropFiles(_ urls: [URL], action: ShelfDropAction) -> Bool {
        endFileDrag()
        guard settings.showsShelf, ShelfDropHandler(store: shelf).handle(urls, action: action) else {
            return false
        }
        haptics.fileDropped()
        if action != .airDrop {
            selectedPage = .shelf
            unseenPages.remove(.shelf)
        }
        return true
    }

    func present(_ alert: IslandAlert) {
        guard alert.page.map(settings.isEnabled) ?? true else {
            return
        }
        record(alert)
        guard settings.showsAlerts else {
            return
        }
        if let alertPage = alert.page, !(isExpanded && page == alertPage) {
            unseenPages.insert(alertPage)
        }
        self.alert = alert
        alertTask?.cancel()
        guard !isHoldingAlert else {
            return
        }
        alertTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(self?.settings.alertSeconds ?? 4))
            guard !Task.isCancelled, self?.alert?.id == alert.id else {
                return
            }
            self?.alert = nil
        }
    }

    func show(_ level: LevelHUD) {
        self.level = level
        levelTask?.cancel()
        levelTask = Task { [weak self] in
            try? await Task.sleep(for: Self.levelDisplayDuration)
            guard !Task.isCancelled else {
                return
            }
            self?.level = nil
        }
    }

    func show(_ notice: AccessoryNotice) {
        accessoryNotice = notice
        accessoryTask?.cancel()
        accessoryTask = Task { [weak self] in
            try? await Task.sleep(for: Self.accessoryDisplayDuration)
            guard !Task.isCancelled else {
                return
            }
            self?.accessoryNotice = nil
        }
    }

    func show(_ event: BatteryEvent) {
        batteryEvent = event
        batteryTask?.cancel()
        batteryTask = Task { [weak self] in
            try? await Task.sleep(for: Self.batteryDisplayDuration)
            guard !Task.isCancelled else {
                return
            }
            self?.batteryEvent = nil
        }
    }

    func openAlert() {
        guard let alert else {
            return
        }
        self.alert = nil
        isHoldingAlert = false
        open(alert)
    }

    func open(_ alert: IslandAlert) {
        if let alertPage = alert.page {
            unseenPages.remove(alertPage)
        }
        switch alert.target {
        case .focusApp(let bundleIdentifier, let sessionID):
            claudeCode.focus(bundleIdentifier: bundleIdentifier, sessionID: sessionID)
        case .pullRequest(let url), .link(let url):
            NSWorkspace.shared.open(url)
        case .update:
            if let updater {
                Task { await updater.install(logFile: SourceRepository.updateLog) }
            }
        }
    }

    func artworkEnlargedChanged(_ isEnlarged: Bool) {
        isArtworkEnlarged = isEnlarged
    }

    func clearAlertHistory() {
        alertHistory.clear()
        unseenPages.remove(.alerts)
    }

    private func record(_ alert: IslandAlert) {
        alertHistory.record(alert)
        if settings.showsAlertHistory, !(isExpanded && page == .alerts) {
            unseenPages.insert(.alerts)
        }
    }

    private func setExpanded(_ expanded: Bool) {
        guard expanded else {
            isExpanded = false
            isArtworkEnlarged = false
            if isHoldingAlert {
                isHoldingAlert = false
                alert = nil
            }
            return
        }
        if alert != nil, !isExpanded {
            isHoldingAlert = true
            alertTask?.cancel()
            return
        }
        if !isExpanded, let defaultPage = settings.defaultPage, settings.isEnabled(defaultPage) {
            selectedPage = defaultPage
        }
        if !isExpanded {
            haptics.islandOpened()
        }
        isExpanded = true
        unseenPages.remove(page)
    }
}
