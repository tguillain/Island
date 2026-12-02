import ClaudeCode
import GitHub
import SelfUpdate
import SwiftUI

struct IslandAlert: Identifiable, Equatable {
    private static let singleLineMessageLength = 52

    let id = UUID()
    let page: IslandPage?
    let title: String
    let message: String
    let symbolName: String
    let tint: Color

    var messageLineCount: Int {
        message.count > Self.singleLineMessageLength ? 2 : 1
    }

    init(claudeCodeAlert alert: ClaudeCodeAlert) {
        page = .claudeCode
        title = "Claude Code · \(alert.projectName)"
        message = alert.message
        symbolName = alert.symbolName
        tint = alert.tint
    }

    init(update: AvailableUpdate) {
        page = nil
        title = "Island update available"
        message = update.summary
        symbolName = "arrow.down.circle.fill"
        tint = .blue
    }

    init(gitHubAlert alert: GitHubAlert) {
        page = .github
        title = "GitHub · \(alert.repository)"
        message = alert.message
        symbolName = alert.symbolName
        tint = alert.tint
    }
}
