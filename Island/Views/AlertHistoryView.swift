import IslandUI
import SwiftUI

struct AlertHistoryView: View {
    let alerts: [IslandAlert]
    let onOpen: (IslandAlert) -> Void

    var body: some View {
        if alerts.isEmpty {
            IslandEmptyState(title: "No alerts yet", message: "Alerts from Claude Code and GitHub show up here.")
        } else {
            TimelineView(.periodic(from: .now, by: 30)) { context in
                IslandRowList(count: alerts.count) {
                    ForEach(alerts) { alert in
                        IslandRow(title: alert.title, subtitle: alert.message, onSelect: { onOpen(alert) }) {
                            Image(systemName: alert.symbolName)
                                .foregroundStyle(IslandTheme.secondary)
                        } detail: { _ in
                            Text(ElapsedTimeLabel.text(since: alert.date, now: context.date))
                        } accessory: {
                            EmptyView()
                        }
                    }
                }
            }
        }
    }
}
