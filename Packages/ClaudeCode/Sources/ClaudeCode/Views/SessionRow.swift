import IslandUI
import SwiftUI

struct SessionRow: View {
    let session: ClaudeCodeSession
    let now: Date
    let hostName: String?
    let onSelect: (() -> Void)?

    var body: some View {
        IslandRow(
            title: session.projectName,
            subtitle: session.status.summary,
            isHighlighted: isWaiting,
            onSelect: onSelect
        ) {
            icon
        } detail: { isHovered in
            RowTime(date: session.lastActivity, now: now, isHovered: isHovered)
        } accessory: {
            EmptyView()
        }
        .help(hostName.map { "Open in \($0)" } ?? "")
    }

    private var isWaiting: Bool {
        if case .needsInput = session.status { true } else { false }
    }

    @ViewBuilder
    private var icon: some View {
        switch session.status {
        case .needsInput:
            Image(systemName: "hand.raised")
                .foregroundStyle(IslandTheme.primary)
        case .working:
            IslandSpinner()
        case .finished:
            Image(systemName: "checkmark")
                .foregroundStyle(IslandTheme.secondary)
        case .idle:
            Image(systemName: "moon.zzz")
                .foregroundStyle(IslandTheme.secondary)
        }
    }
}

/// How long ago the row moved; an arrow once the pointer is over it.
struct RowTime: View {
    let date: Date
    let now: Date
    let isHovered: Bool

    var body: some View {
        if isHovered {
            Image(systemName: "arrow.up.forward")
        } else {
            Text(ElapsedTimeLabel.text(since: date, now: now))
        }
    }
}
