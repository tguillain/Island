import AppleMusic
import IslandUI
import SwiftUI

/// The one value of the open page, on the right of the camera. A level or a notice that
/// arrives while the island is open takes its place for a moment.
struct PageValueView: View {
    let model: IslandModel

    var body: some View {
        if let level = model.level {
            Image(systemName: level.symbolName)
                .font(.system(size: 13, weight: .medium))
                .contentTransition(.symbolEffect(.replace))
                .accessibilityHidden(true)
            LevelBar(level: level.displayedLevel)
                .frame(width: 72, height: 6)
        } else if let notice = model.accessoryNotice {
            Image(systemName: notice.symbolName)
                .accessibilityLabel(notice.name)
            if let level = notice.battery?.headphones {
                Text("\(level)%")
                    .foregroundStyle(AccessoryNoticeView.tint(for: level))
            }
        } else if let event = model.batteryEvent {
            Text("\(event.status.percentage)%")
                .foregroundStyle(event.tint)
            BatteryGauge(level: Double(event.status.percentage) / 100, tint: event.tint)
        } else {
            value
        }
    }

    @ViewBuilder
    private var value: some View {
        switch model.page {
        case .music:
            if model.player.hasActivity {
                EqualizerBars(player: model.player)
            } else {
                quiet("Idle")
            }
        case .claudeCode:
            claudeCodeValue
        case .github:
            gitHubValue
        case .shelf:
            if model.shelf.fileCount == 0 {
                quiet("Empty")
            } else {
                Text(model.shelf.fileCount == 1 ? "1 file" : "\(model.shelf.fileCount) files")
            }
        case .alerts:
            if model.alertHistory.alerts.isEmpty {
                quiet("None")
            } else {
                Button("Clear", action: model.clearAlertHistory)
                    .buttonStyle(.plain)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(IslandTheme.quiet)
                    .help("Clear the alert history")
            }
        }
    }

    @ViewBuilder
    private var claudeCodeValue: some View {
        let monitor = model.claudeCode
        if monitor.waitingCount > 0 {
            Text("\(monitor.waitingCount) waiting")
                .foregroundStyle(IslandTheme.attention)
        } else if monitor.failedCount > 0 {
            Text("\(monitor.failedCount) failed")
                .foregroundStyle(IslandTheme.failure)
        } else if monitor.workingCount > 0 {
            quiet("\(monitor.workingCount) working")
        } else {
            quiet("Idle")
        }
    }

    @ViewBuilder
    private var gitHubValue: some View {
        let monitor = model.gitHub
        if monitor.failingCount > 0 {
            Text("\(monitor.failingCount) failed")
                .foregroundStyle(IslandTheme.failure)
        } else if monitor.reviewCount > 0 {
            Text("\(monitor.reviewCount) to review")
        } else if !monitor.pullRequests.isEmpty {
            quiet("\(monitor.pullRequests.count) open")
        } else {
            switch monitor.availability {
            case .loading:
                quiet("Loading")
            case .ready:
                quiet("All clear")
            case .unavailable(.signedOut):
                quiet("Not connected")
            case .unavailable(.missingCLI):
                quiet("Not installed")
            case .unavailable(.unreachable):
                quiet("Offline")
            }
        }
    }

    private func quiet(_ text: String) -> some View {
        Text(text)
            .foregroundStyle(IslandTheme.secondary)
    }
}
