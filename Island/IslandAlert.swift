import ClaudeCode
import GitHub
import SwiftUI

struct IslandAlert: Identifiable, Equatable {
    let id = UUID()
    let page: IslandPage
    let title: String
    let message: String
    let symbolName: String
    let tint: Color

    init(claudeCodeAlert alert: ClaudeCodeAlert) {
        page = .claudeCode
        title = "Claude Code · \(alert.projectName)"
        message = alert.message
        symbolName = alert.symbolName
        tint = alert.tint
    }

    init(gitHubAlert alert: GitHubAlert) {
        page = .github
        title = "GitHub · \(alert.repository)"
        message = alert.message
        symbolName = alert.symbolName
        tint = alert.tint
    }
}
