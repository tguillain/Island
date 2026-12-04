import FileShelf
import Foundation
import NotchPanel
import Observation

@MainActor
@Observable
final class IslandSettings {
    static let gitHubRefreshChoices = [30, 60, 120, 300]
    static let permissionTimeoutChoices = [15, 30, 60, 120, 300]

    private enum Key {
        static let showsAppleMusic = "showsAppleMusic"
        static let showsClaudeCode = "showsClaudeCode"
        static let showsGitHub = "showsGitHub"
        static let findsMissingArtwork = "findsMissingArtwork"
        static let showsAlerts = "showsAlerts"
        static let alertSeconds = "alertSeconds"
        static let openDelayMilliseconds = "openDelayMilliseconds"
        static let gitHubRefreshSeconds = "gitHubRefreshSeconds"
        static let screenSelection = "screenSelection"
        static let answersPermissions = "answersPermissions"
        static let showsShelf = "showsShelf"
        static let hapticFeedback = "hapticFeedback"
        static let shelfRetention = "shelfRetention"
        static let permissionTimeoutSeconds = "permissionTimeoutSeconds"
        static let showsLevels = "showsLevels"
        static let showsBattery = "showsBattery"
        static let checksForUpdates = "checksForUpdates"
        static let showsAlertHistory = "showsAlertHistory"
        static let keyboardShortcut = "keyboardShortcut"
        static let pageOrder = "pageOrder"
        static let defaultPage = "defaultPage"
        static let showsAccessories = "showsAccessories"
    }

    @ObservationIgnored private let defaults: UserDefaults

    var showsAppleMusic: Bool {
        didSet { defaults.set(showsAppleMusic, forKey: Key.showsAppleMusic) }
    }

    var showsClaudeCode: Bool {
        didSet { defaults.set(showsClaudeCode, forKey: Key.showsClaudeCode) }
    }

    var showsGitHub: Bool {
        didSet { defaults.set(showsGitHub, forKey: Key.showsGitHub) }
    }

    var findsMissingArtwork: Bool {
        didSet { defaults.set(findsMissingArtwork, forKey: Key.findsMissingArtwork) }
    }

    var showsAlerts: Bool {
        didSet { defaults.set(showsAlerts, forKey: Key.showsAlerts) }
    }

    var alertSeconds: Double {
        didSet { defaults.set(alertSeconds, forKey: Key.alertSeconds) }
    }

    var openDelayMilliseconds: Double {
        didSet { defaults.set(openDelayMilliseconds, forKey: Key.openDelayMilliseconds) }
    }

    var gitHubRefreshSeconds: Int {
        didSet { defaults.set(gitHubRefreshSeconds, forKey: Key.gitHubRefreshSeconds) }
    }

    var screenSelection: ScreenSelection {
        didSet { defaults.set(screenSelection.storedValue, forKey: Key.screenSelection) }
    }

    var answersPermissions: Bool {
        didSet { defaults.set(answersPermissions, forKey: Key.answersPermissions) }
    }

    var permissionTimeoutSeconds: Int {
        didSet { defaults.set(permissionTimeoutSeconds, forKey: Key.permissionTimeoutSeconds) }
    }

    var showsShelf: Bool {
        didSet { defaults.set(showsShelf, forKey: Key.showsShelf) }
    }

    var hapticFeedback: Bool {
        didSet { defaults.set(hapticFeedback, forKey: Key.hapticFeedback) }
    }

    var shelfRetention: ShelfRetention {
        didSet { defaults.set(shelfRetention.rawValue, forKey: Key.shelfRetention) }
    }

    var showsLevels: Bool {
        didSet { defaults.set(showsLevels, forKey: Key.showsLevels) }
    }

    var showsBattery: Bool {
        didSet { defaults.set(showsBattery, forKey: Key.showsBattery) }
    }

    var checksForUpdates: Bool {
        didSet { defaults.set(checksForUpdates, forKey: Key.checksForUpdates) }
    }

    var showsAlertHistory: Bool {
        didSet { defaults.set(showsAlertHistory, forKey: Key.showsAlertHistory) }
    }

    var keyboardShortcut: KeyboardShortcut {
        didSet { defaults.set(keyboardShortcut.rawValue, forKey: Key.keyboardShortcut) }
    }

    var pageOrder: [IslandPage] {
        didSet { defaults.set(pageOrder.map(\.rawValue), forKey: Key.pageOrder) }
    }

    var defaultPage: IslandPage? {
        didSet { defaults.set(defaultPage?.rawValue ?? -1, forKey: Key.defaultPage) }
    }

    var showsAccessories: Bool {
        didSet { defaults.set(showsAccessories, forKey: Key.showsAccessories) }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        defaults.register(defaults: [
            Key.showsAppleMusic: true,
            Key.showsClaudeCode: true,
            Key.showsGitHub: true,
            Key.findsMissingArtwork: true,
            Key.showsAlerts: true,
            Key.alertSeconds: 4.0,
            Key.openDelayMilliseconds: 0.0,
            Key.gitHubRefreshSeconds: 60,
            Key.screenSelection: ScreenSelection.automatic.storedValue,
            Key.answersPermissions: true,
            Key.showsShelf: true,
            Key.hapticFeedback: true,
            Key.shelfRetention: ShelfRetention.day.rawValue,
            Key.permissionTimeoutSeconds: 60,
            Key.showsLevels: true,
            Key.showsBattery: true,
            Key.checksForUpdates: true,
            Key.showsAlertHistory: true,
            Key.keyboardShortcut: KeyboardShortcut.controlOptionI.rawValue,
            Key.defaultPage: -1,
            Key.showsAccessories: true,
        ])
        showsAppleMusic = defaults.bool(forKey: Key.showsAppleMusic)
        showsClaudeCode = defaults.bool(forKey: Key.showsClaudeCode)
        showsGitHub = defaults.bool(forKey: Key.showsGitHub)
        findsMissingArtwork = defaults.bool(forKey: Key.findsMissingArtwork)
        showsAlerts = defaults.bool(forKey: Key.showsAlerts)
        alertSeconds = defaults.double(forKey: Key.alertSeconds)
        openDelayMilliseconds = defaults.double(forKey: Key.openDelayMilliseconds)
        gitHubRefreshSeconds = defaults.integer(forKey: Key.gitHubRefreshSeconds)
        screenSelection = ScreenSelection(storedValue: defaults.string(forKey: Key.screenSelection) ?? "")
        answersPermissions = defaults.bool(forKey: Key.answersPermissions)
        showsShelf = defaults.bool(forKey: Key.showsShelf)
        hapticFeedback = defaults.bool(forKey: Key.hapticFeedback)
        shelfRetention = ShelfRetention(rawValue: defaults.string(forKey: Key.shelfRetention) ?? "") ?? .day
        permissionTimeoutSeconds = defaults.integer(forKey: Key.permissionTimeoutSeconds)
        showsLevels = defaults.bool(forKey: Key.showsLevels)
        showsBattery = defaults.bool(forKey: Key.showsBattery)
        checksForUpdates = defaults.bool(forKey: Key.checksForUpdates)
        showsAlertHistory = defaults.bool(forKey: Key.showsAlertHistory)
        pageOrder = IslandPage.ordered(from: defaults.array(forKey: Key.pageOrder) as? [Int] ?? [])
        showsAccessories = defaults.bool(forKey: Key.showsAccessories)
        defaultPage = IslandPage(rawValue: defaults.integer(forKey: Key.defaultPage))
        keyboardShortcut = KeyboardShortcut(rawValue: defaults.string(forKey: Key.keyboardShortcut) ?? "") ?? .controlOptionI
    }

    var enabledPages: [IslandPage] {
        pageOrder.filter(isEnabled)
    }

    func isEnabled(_ page: IslandPage) -> Bool {
        switch page {
        case .music:
            showsAppleMusic
        case .claudeCode:
            showsClaudeCode
        case .github:
            showsGitHub
        case .shelf:
            showsShelf
        case .alerts:
            showsAlertHistory
        }
    }

    func move(_ page: IslandPage, by offset: Int) {
        guard let index = pageOrder.firstIndex(of: page), pageOrder.indices.contains(index + offset) else {
            return
        }
        pageOrder.swapAt(index, index + offset)
    }

    func isLastEnabled(_ page: IslandPage) -> Bool {
        enabledPages == [page]
    }
}
