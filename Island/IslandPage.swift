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

    func moved(_ direction: SwipeDirection) -> IslandPage {
        let offset = direction == .next ? 1 : -1
        return IslandPage(rawValue: rawValue + offset) ?? self
    }
}
