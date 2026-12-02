import NotchPanel

enum IslandPage: Int, CaseIterable, Identifiable, Codable {
    case music
    case claudeCode
    case github
    case shelf
    case alerts

    var id: Int {
        rawValue
    }

    var title: String {
        switch self {
        case .music:
            "Apple Music"
        case .claudeCode:
            "Claude Code"
        case .github:
            "GitHub"
        case .shelf:
            "Shelf"
        case .alerts:
            "Alerts"
        }
    }

    var symbolName: String {
        switch self {
        case .music:
            "music.note"
        case .claudeCode:
            "terminal"
        case .github:
            "arrow.triangle.pull"
        case .shelf:
            "tray"
        case .alerts:
            "bell"
        }
    }

    func moved(_ direction: SwipeDirection, within pages: [IslandPage]) -> IslandPage {
        guard let index = pages.firstIndex(of: self) else {
            return pages.first ?? self
        }
        let target = index + (direction == .next ? 1 : -1)
        return pages.indices.contains(target) ? pages[target] : self
    }
}
