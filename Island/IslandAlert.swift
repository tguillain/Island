import ClaudeCode
import GitHub
import Foundation
import SelfUpdate

struct IslandAlert: Identifiable, Equatable, Codable {
    enum Target: Equatable, Codable {
        case focusApp(bundleIdentifier: String?, sessionID: String? = nil)
        case pullRequest(URL)
        case link(URL)
        case update
    }

    enum Status: String, Codable {
        case waiting
        case done
        case failed
        case passed
        case review
        case update
    }

    let id: UUID
    let date: Date
    let page: IslandPage?
    let title: String
    let message: String
    let symbolName: String
    let target: Target
    /// The project or repository, for the banner. Missing from alerts saved by older versions.
    let subject: String?
    let status: Status?

    init(claudeCodeAlert alert: ClaudeCodeAlert) {
        let status: Status = switch alert.kind {
        case .needsInput: .waiting
        case .finished: .done
        case .failed: .failed
        }
        self.init(
            page: .claudeCode,
            title: "\(alert.source == .koboWorkflow ? "Kōbō" : "Claude Code") · \(alert.projectName)",
            message: alert.message,
            symbolName: alert.symbolName,
            target: alert.link.map(Target.link) ?? .focusApp(bundleIdentifier: alert.hostBundleIdentifier, sessionID: alert.sessionID),
            subject: alert.projectName,
            status: status
        )
    }

    init(update: AvailableUpdate) {
        self.init(
            page: nil,
            title: "Island update available",
            message: update.summary,
            symbolName: "arrow.down.circle",
            target: .update,
            subject: "Island",
            status: .update
        )
    }

    init(gitHubAlert alert: GitHubAlert) {
        let status: Status = switch alert.kind {
        case .ciFailed: .failed
        case .ciPassed: .passed
        case .reviewRequested: .review
        }
        self.init(
            page: .github,
            title: "GitHub · \(alert.repository)",
            message: alert.message,
            symbolName: alert.symbolName,
            target: .pullRequest(alert.url),
            subject: alert.repository,
            status: status
        )
    }

    func backdated(by interval: TimeInterval) -> IslandAlert {
        IslandAlert(
            page: page,
            title: title,
            message: message,
            symbolName: symbolName,
            target: target,
            subject: subject,
            status: status,
            date: date.addingTimeInterval(-interval)
        )
    }

    private init(
        page: IslandPage?,
        title: String,
        message: String,
        symbolName: String,
        target: Target,
        subject: String?,
        status: Status?,
        date: Date = Date()
    ) {
        id = UUID()
        self.date = date
        self.page = page
        self.title = title
        self.message = message
        self.symbolName = symbolName
        self.target = target
        self.subject = subject
        self.status = status
    }
}
