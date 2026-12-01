import AppKit
import AppleMusic
import ClaudeCode
import GitHub
import NotchPanel
import Observation

enum IslandPresentation: Equatable {
    case compact
    case alert(IslandAlert)
    case expanded
}

@MainActor
@Observable
final class IslandModel {
    static let compactEarWidth: CGFloat = 44
    static let compactEarWidthPerExtraItem: CGFloat = 22
    static let widestCompactEarWidth: CGFloat = compactEarWidth + 2 * compactEarWidthPerExtraItem
    static let expandedWidth: CGFloat = 400
    static let expandedContentHeight: CGFloat = 150
    static let alertContentHeight: CGFloat = 58
    static let collapseDelay: Duration = .milliseconds(250)
    static let alertDuration: Duration = .seconds(4)

    let geometry: NotchGeometry
    let player: AppleMusicPlayer
    let claudeCode: ClaudeCodeMonitor
    let gitHub: GitHubMonitor
    private(set) var isExpanded = false
    private(set) var page: IslandPage = .music
    private(set) var alert: IslandAlert?
    private(set) var unseenPages: Set<IslandPage> = []
    @ObservationIgnored private var collapseTask: Task<Void, Never>?
    @ObservationIgnored private var alertTask: Task<Void, Never>?

    init(geometry: NotchGeometry, player: AppleMusicPlayer, claudeCode: ClaudeCodeMonitor, gitHub: GitHubMonitor) {
        self.geometry = geometry
        self.player = player
        self.claudeCode = claudeCode
        self.gitHub = gitHub
    }

    var presentation: IslandPresentation {
        if isExpanded {
            return .expanded
        }
        if let alert {
            return .alert(alert)
        }
        return .compact
    }

    var showsMusicActivity: Bool {
        player.hasActivity
    }

    var showsClaudeCodeActivity: Bool {
        claudeCode.headline != nil
    }

    var showsGitHubActivity: Bool {
        gitHub.headline != nil
    }

    var showsCompactActivity: Bool {
        compactTrailingItemCount > 0
    }

    var compactTrailingItemCount: Int {
        [showsMusicActivity, showsClaudeCodeActivity, showsGitHubActivity].filter { $0 }.count
    }

    var compactEarWidth: CGFloat {
        Self.compactEarWidth + CGFloat(max(compactTrailingItemCount - 1, 0)) * Self.compactEarWidthPerExtraItem
    }

    var islandSize: CGSize {
        let notch = geometry.notchSize
        let wideWidth = max(Self.expandedWidth, notch.width + 2 * Self.widestCompactEarWidth)
        switch presentation {
        case .expanded:
            return CGSize(width: wideWidth, height: notch.height + Self.expandedContentHeight)
        case .alert:
            return CGSize(width: wideWidth, height: notch.height + Self.alertContentHeight)
        case .compact where showsCompactActivity:
            return CGSize(width: notch.width + 2 * compactEarWidth, height: notch.height)
        case .compact:
            return notch
        }
    }

    var earWidth: CGFloat {
        (islandSize.width - geometry.notchSize.width) / 2
    }

    var hitRect: CGRect {
        geometry.topCenteredRect(size: islandSize)
    }

    var canvasFrame: CGRect {
        let width = max(Self.expandedWidth, geometry.notchSize.width + 2 * Self.widestCompactEarWidth) + 80
        let height = geometry.notchSize.height + Self.expandedContentHeight + 40
        return geometry.topCenteredRect(size: CGSize(width: width, height: height))
    }

    func pointerChanged(isInside: Bool) {
        collapseTask?.cancel()
        if isInside {
            expand()
            return
        }
        collapseTask = Task { [weak self] in
            try? await Task.sleep(for: Self.collapseDelay)
            guard !Task.isCancelled else {
                return
            }
            self?.isExpanded = false
        }
    }

    func swipe(_ direction: SwipeDirection) {
        guard isExpanded else {
            return
        }
        select(page.moved(direction))
    }

    func select(_ page: IslandPage) {
        self.page = page
        unseenPages.remove(page)
    }

    func present(_ alert: IslandAlert) {
        if !(isExpanded && page == alert.page) {
            unseenPages.insert(alert.page)
        }
        self.alert = alert
        alertTask?.cancel()
        alertTask = Task { [weak self] in
            try? await Task.sleep(for: Self.alertDuration)
            guard !Task.isCancelled, self?.alert?.id == alert.id else {
                return
            }
            self?.alert = nil
        }
    }

    private func expand() {
        if let alert {
            page = alert.page
            self.alert = nil
        }
        isExpanded = true
        unseenPages.remove(page)
    }
}
