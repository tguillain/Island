import SwiftUI

public struct GitHubExpandedView: View {
    private static let visiblePullRequestCount = 3

    private let monitor: GitHubMonitor

    public init(monitor: GitHubMonitor) {
        self.monitor = monitor
    }

    public var body: some View {
        switch monitor.availability {
        case .loading where monitor.pullRequests.isEmpty:
            placeholder(symbol: "arrow.triangle.pull", text: "Loading pull requests…")
        case .unavailable(let message) where monitor.pullRequests.isEmpty:
            placeholder(symbol: "exclamationmark.triangle", text: message)
        case .loading, .ready, .unavailable:
            if monitor.pullRequests.isEmpty {
                placeholder(symbol: "checkmark.circle", text: "No open pull requests")
            } else {
                list
            }
        }
    }

    private var list: some View {
        VStack(spacing: 0) {
            ForEach(Array(monitor.pullRequests.prefix(Self.visiblePullRequestCount).enumerated()), id: \.element.id) { index, pullRequest in
                if index > 0 {
                    GitHubPalette.divider.frame(height: 0.5)
                }
                PullRequestRow(pullRequest: pullRequest, actionState: monitor.actionStates[pullRequest.id]) { action in
                    monitor.perform(action, on: pullRequest)
                }
            }
            Spacer(minLength: 0)
        }
    }

    private func placeholder(symbol: String, text: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: symbol)
                .font(.system(size: 22))
            Text(text)
                .font(.system(size: 13))
                .multilineTextAlignment(.center)
        }
        .foregroundStyle(GitHubPalette.tertiaryText)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
