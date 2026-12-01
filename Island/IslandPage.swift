import NotchPanel

enum IslandPage: Int, CaseIterable, Identifiable {
    case music
    case claudeCode
    case github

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
