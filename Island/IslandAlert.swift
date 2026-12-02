import ClaudeCode
import GitHub
import SelfUpdate
import SwiftUI

struct IslandAlert: Identifiable, Equatable {
    enum Target: Equatable {
        case claudeCode(ClaudeCodeAlert)
        case pullRequest(URL)
        case update
    }

    private static let singleLineMessageLength = 52

    let id = UUID()
    let date = Date()
    let page: IslandPage?
    let title: String
    let message: String
    let symbolName: String
    let tint: Color
    let target: Target

    var messageLineCount: Int {
        message.count > Self.singleLineMessageLength ? 2 : 1
    }

    init(claudeCodeAlert alert: ClaudeCodeAlert) {
        page = .claudeCode
        target = .claudeCode(alert)
        title = "Claude Code · \(alert.projectName)"
        message = alert.message
        symbolName = alert.symbolName
        tint = alert.tint
    }

    init(update: AvailableUpdate) {
        page = nil
        target = .update
        title = "Island update available"
        message = update.summary
        symbolName = "arrow.down.circle.fill"
        tint = .blue
    }

    init(gitHubAlert alert: GitHubAlert) {
        page = .github
        target = .pullRequest(alert.url)
        title = "GitHub · \(alert.repository)"
        message = alert.message
        symbolName = alert.symbolName
        tint = alert.tint
    }
}
