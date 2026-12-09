import ClaudeCode
import GitHub
import SelfUpdate
import SwiftUI

struct IslandAlert: Identifiable, Equatable, Codable {
    enum Target: Equatable, Codable {
        case focusApp(bundleIdentifier: String?, sessionID: String? = nil)
        case pullRequest(URL)
        case link(URL)
        case update
    }

    private static let singleLineMessageLength = 52

    let id: UUID
    let date: Date
    let page: IslandPage?
    let title: String
    let message: String
    let symbolName: String
    let resolvedTint: Color.Resolved
    let target: Target

    var tint: Color {
        Color(resolvedTint)
    }

    var messageLineCount: Int {
        message.count > Self.singleLineMessageLength ? 2 : 1
    }

    init(claudeCodeAlert alert: ClaudeCodeAlert) {
        self.init(
            page: .claudeCode,
            title: "\(alert.source == .koboWorkflow ? "Kōbō" : "Claude Code") · \(alert.projectName)",
            message: alert.message,
            symbolName: alert.symbolName,
            tint: alert.tint,
            target: alert.link.map(Target.link) ?? .focusApp(bundleIdentifier: alert.hostBundleIdentifier, sessionID: alert.sessionID)
        )
    }

    init(update: AvailableUpdate) {
        self.init(
            page: nil,
            title: "Island update available",
            message: update.summary,
            symbolName: "arrow.down.circle.fill",
            tint: .blue,
            target: .update
        )
    }

    init(gitHubAlert alert: GitHubAlert) {
        self.init(
            page: .github,
            title: "GitHub · \(alert.repository)",
            message: alert.message,
            symbolName: alert.symbolName,
            tint: alert.tint,
            target: .pullRequest(alert.url)
        )
    }

    func backdated(by interval: TimeInterval) -> IslandAlert {
        IslandAlert(
            page: page,
            title: title,
            message: message,
            symbolName: symbolName,
            tint: tint,
            target: target,
            date: date.addingTimeInterval(-interval)
        )
    }

    private init(
        page: IslandPage?,
        title: String,
        message: String,
        symbolName: String,
        tint: Color,
        target: Target,
        date: Date = Date()
    ) {
        id = UUID()
        self.date = date
        self.page = page
        self.title = title
        self.message = message
        self.symbolName = symbolName
        resolvedTint = tint.resolve(in: EnvironmentValues())
        self.target = target
    }
}
