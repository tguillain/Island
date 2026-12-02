import AppKit
import SwiftUI

struct PullRequestRow: View {
    let pullRequest: PullRequestSummary
    let actionState: PullRequestActionState?
    let onAction: (PullRequestAction) -> Void

    var body: some View {
        HStack(spacing: 8) {
            Button {
                NSWorkspace.shared.open(pullRequest.url)
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: symbolName)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(GitHubPalette.color(for: pullRequest))
                        .frame(width: 16)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(pullRequest.title)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(.white)
                        Text(PullRequestStatusText.subtitle(for: pullRequest))
                            .font(.system(size: 12))
                            .foregroundStyle(GitHubPalette.secondaryText)
                    }
                    .lineLimit(1)
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 5)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("Open #\(pullRequest.number) on GitHub")
            if let action = pullRequest.availableAction {
                PullRequestActionButton(action: action, state: actionState) {
                    onAction(action)
                }
            }
            statusDot
        }
    }

    private var symbolName: String {
        switch pullRequest.role {
        case .authored:
            "arrow.triangle.pull"
        case .reviewRequested:
            "eye"
        }
    }

    private var statusDot: some View {
        Circle()
            .fill(GitHubPalette.color(for: pullRequest))
            .frame(width: 8, height: 8)
            .phaseAnimator([1.0, 0.35]) { dot, opacity in
                dot.opacity(pullRequest.ciState == .running ? opacity : 1)
            } animation: { _ in
                .easeInOut(duration: 0.6)
            }
    }
}
