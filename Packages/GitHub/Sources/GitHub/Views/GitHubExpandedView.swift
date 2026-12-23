import AppKit
import IslandUI
import SwiftUI

public struct GitHubExpandedView: View {
    private let monitor: GitHubMonitor
    @State private var copiedCommand: String?

    public init(monitor: GitHubMonitor) {
        self.monitor = monitor
    }

    public var body: some View {
        if !monitor.pullRequests.isEmpty {
            list
        } else {
            switch monitor.availability {
            case .loading:
                IslandEmptyState(title: "Loading pull requests", message: "Asking GitHub…")
            case .unavailable(let problem):
                unavailable(problem)
            case .ready:
                IslandEmptyState(title: "No open pull requests", message: "Yours and the reviews you owe show up here.")
            }
        }
    }

    private var list: some View {
        IslandRowList(count: monitor.pullRequests.count) {
            ForEach(monitor.pullRequests) { pullRequest in
                PullRequestRow(pullRequest: pullRequest, actionState: monitor.actionStates[pullRequest.id]) { action in
                    monitor.perform(action, on: pullRequest)
                }
            }
        }
    }

    private func unavailable(_ problem: GitHubProblem) -> some View {
        IslandEmptyState(
            title: problem.title,
            message: problem.message,
            buttonTitle: problem.command.map { copiedCommand == $0 ? "Copied" : "Copy Command" } ?? "Try Again"
        ) {
            guard let command = problem.command else {
                monitor.refreshNow()
                return
            }
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(command, forType: .string)
            copiedCommand = command
        }
    }
}
