import AppKit
import IslandUI
import SwiftUI

struct PullRequestRow: View {
    let pullRequest: PullRequestSummary
    let actionState: PullRequestActionState?
    let onAction: (PullRequestAction) -> Void

    var body: some View {
        IslandRow(
            title: pullRequest.title,
            subtitle: PullRequestStatusText.subtitle(for: pullRequest),
            onSelect: { NSWorkspace.shared.open(pullRequest.url) }
        ) {
            icon
                .foregroundStyle(IslandTheme.secondary)
        } detail: { _ in
            EmptyView()
        } accessory: {
            if let action = pullRequest.availableAction {
                PullRequestActionButton(action: action, state: actionState) {
                    onAction(action)
                }
            }
        }
        .help("Open #\(pullRequest.number) on GitHub")
    }

    @ViewBuilder
    private var icon: some View {
        switch (pullRequest.role, pullRequest.ciState) {
        case (.reviewRequested, _):
            Image(systemName: "eye")
        case (.authored, .failing):
            Image(systemName: "xmark.circle")
        case (.authored, .running):
            IslandSpinner()
        case (.authored, .passing):
            Image(systemName: "checkmark.circle")
        case (.authored, .none):
            Image(systemName: "arrow.triangle.pull")
        }
    }
}
