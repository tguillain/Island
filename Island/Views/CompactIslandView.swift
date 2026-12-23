import AppleMusic
import IslandUI
import NotchPanel
import SwiftUI

struct CompactIslandView: View {
    let model: IslandModel

    var body: some View {
        HStack(spacing: 0) {
            if let activity = model.compactArrangement.attached {
                leading(activity)
                    .frame(width: IslandLayout.compactSide)
                Spacer(minLength: model.geometry.notchSize.width)
                trailing(activity)
                    .frame(width: IslandLayout.compactSide)
            }
        }
        .frame(height: model.geometry.notchSize.height)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func leading(_ activity: CompactActivity) -> some View {
        if activity == .music {
            ArtworkView(image: model.player.artwork, size: 22, cornerRadius: 7)
                .accessibilityLabel(model.player.track?.title ?? "Apple Music")
        } else {
            Image(systemName: activity.sourceSymbolName)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(IslandTheme.primary)
                .accessibilityLabel(activity.sourceName)
        }
    }

    @ViewBuilder
    private func trailing(_ activity: CompactActivity) -> some View {
        switch activity {
        case .music:
            EqualizerBars(player: model.player)
        case .claudeWorking, .checksRunning:
            IslandSpinner(size: 16)
        case .claudeWaiting:
            status("hand.raised", color: IslandTheme.attention, label: "Waiting for you")
        case .checksFailed:
            status("xmark.circle", color: IslandTheme.failure, label: "Checks failed")
        case .reviewRequested:
            status("eye", color: IslandTheme.primary, label: "Review requested")
        }
    }

    private func status(_ symbol: String, color: Color, label: String) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(color)
            .accessibilityLabel(label)
    }
}

/// The other activities, each in its own small island beside the camera.
struct DetachedActivities: View {
    let model: IslandModel

    var body: some View {
        let arrangement = model.compactArrangement
        let offset = model.layout.detachedOffset
        ZStack(alignment: .top) {
            if let activity = arrangement.leading {
                bubble(activity)
                    .offset(x: -offset)
            }
            if let activity = arrangement.trailing {
                bubble(activity)
                    .offset(x: offset)
            }
        }
        .padding(.top, max(0, (model.geometry.notchSize.height - IslandLayout.detachedDiameter) / 2))
    }

    private func bubble(_ activity: CompactActivity) -> some View {
        Group {
            if activity == .music {
                ArtworkView(image: model.player.artwork, size: 18, cornerRadius: 9)
            } else {
                Image(systemName: activity.sourceSymbolName)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(IslandTheme.primary)
            }
        }
        .frame(width: IslandLayout.detachedDiameter, height: IslandLayout.detachedDiameter)
        .background(.black, in: Circle())
        .accessibilityElement()
        .accessibilityLabel(activity.sourceName)
    }
}

private extension CompactActivity {
    var sourceSymbolName: String {
        switch self {
        case .claudeWaiting, .claudeWorking:
            IslandPage.claudeCode.symbolName
        case .checksFailed, .reviewRequested, .checksRunning:
            IslandPage.github.symbolName
        case .music:
            IslandPage.music.symbolName
        }
    }

    var sourceName: String {
        switch self {
        case .claudeWaiting:
            "Claude Code is waiting for you"
        case .claudeWorking:
            "Claude Code is working"
        case .checksFailed:
            "GitHub checks failed"
        case .reviewRequested:
            "GitHub review requested"
        case .checksRunning:
            "GitHub checks running"
        case .music:
            "Apple Music"
        }
    }
}
