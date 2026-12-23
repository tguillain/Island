import AppKit
import AppleMusic
import AudioOutput
import ClaudeCode
import FileShelf
import GitHub
import IslandUI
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

/// The content under the camera band whose height the island follows.
enum IslandContentKey: Hashable {
    case page(IslandPage)
    case alert
    case permission
    case fileDrop
    case accessory
}

@MainActor
@Observable
final class IslandModel {
    /// Used for the frame before a content has reported its height.
    private static let estimatedContentHeight: CGFloat = 144
    /// Tallest content the panel has room for: a long permission request.
    private static let tallestContentHeight: CGFloat = 440
    private static let canvasMargin: CGFloat = 60
    static let collapseDelay: Duration = .milliseconds(250)
    static let levelDisplayDuration: Duration = .milliseconds(1500)
    static let batteryDisplayDuration: Duration = .seconds(3)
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
    private var contentHeights: [IslandContentKey: CGFloat] = [:]
    @ObservationIgnored var hookSettingsURL = ClaudeCodeHooks.userSettingsURL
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
    @ObservationIgnored private var isPointerInside = false
    @ObservationIgnored private var pointerHold = PointerHold()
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

    /// What the closed island has to show. The shelf count stays on its page.
    var compactActivities: [CompactActivity] {
        var activities: [CompactActivity] = []
        if settings.showsClaudeCode {
            switch claudeCode.headline {
            case .needsInput:
                activities.append(.claudeWaiting)
            case .working:
                activities.append(.claudeWorking)
            case nil:
                break
            }
        }
        if settings.showsGitHub {
            switch gitHub.headline {
            case .failing:
                activities.append(.checksFailed)
            case .reviewRequested:
                activities.append(.reviewRequested)
            case .running:
                activities.append(.checksRunning)
            case nil:
                break
            }
        }
        if settings.showsAppleMusic && player.hasActivity {
            activities.append(.music)
        }
        return activities
    }

    var compactArrangement: CompactArrangement {
        CompactArrangement(compactActivities)
    }

    var layout: IslandLayout {
        IslandLayout(notchWidth: geometry.notchSize.width)
    }

    var contentKey: IslandContentKey? {
        switch presentation {
        case .expanded:
            .page(page)
        case .alert:
            .alert
        case .permission:
            .permission
        case .fileDrop:
            .fileDrop
        case .accessory:
            .accessory
        case .compact, .level, .battery:
            nil
        }
    }

    var islandSize: CGSize {
        let notch = geometry.notchSize
        if let contentKey {
            let contentHeight = contentHeights[contentKey] ?? Self.estimatedContentHeight
            return CGSize(width: layout.expandedWidth, height: notch.height + contentHeight)
        }
        switch presentation {
        case .level, .battery:
            return CGSize(width: layout.meterWidth, height: notch.height)
        default:
            return compactArrangement.attached == nil ? notch : CGSize(width: layout.compactWidth, height: notch.height)
        }
    }

    var sideWidth: CGFloat {
        layout.side(of: islandSize.width)
    }

    /// The shapes on screen, which are all that takes the pointer.
    var drawnRects: [CGRect] {
        let island = geometry.topCenteredRect(size: islandSize)
        guard presentation == .compact else {
            return [island]
        }
        let arrangement = compactArrangement
        var rects = [island]
        if arrangement.leading != nil {
            rects.append(layout.detachedFrame(onLeadingSide: true, beside: island))
        }
        if arrangement.trailing != nil {
            rects.append(layout.detachedFrame(onLeadingSide: false, beside: island))
        }
        return rects
    }

    func pointerState(at point: CGPoint) -> PointerState {
        pointerHold.state(at: point, drawn: drawnRects)
    }

    /// A click where the island was a moment ago closes it.
    func pointerPressed(at point: CGPoint) {
        if pointerHold.isOnFreedArea(point, drawn: drawnRects) {
            collapse()
        }
    }

    var canvasFrame: CGRect {
        geometry.topCenteredRect(size: CGSize(
            width: layout.expandedWidth + 2 * Self.canvasMargin,
            height: geometry.notchSize.height + Self.tallestContentHeight + Self.canvasMargin
        ))
    }

    func contentHeightChanged(_ height: CGFloat, for key: IslandContentKey) {
        guard height > 0, contentHeights[key] != height else {
            return
        }
        contentHeights[key] = height
    }

    func pointerChanged(isInside: Bool) {
        // Passing clicks through changes the pointer's state without it entering or leaving.
        guard isInside != isPointerInside else {
            return
        }
        isPointerInside = isInside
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
            if isExpanded && isPointerInside {
                pointerHold.hold(geometry.topCenteredRect(size: islandSize), pointer: NSEvent.mouseLocation)
            }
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

    #if DEBUG
    /// Sets the unseen dots of a sample rendering.
    func showUnseen(_ pages: Set<IslandPage>) {
        unseenPages = pages
    }
    #endif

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
        if !expanded {
            pointerHold.release()
        }
        guard expanded else {
            isExpanded = false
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
