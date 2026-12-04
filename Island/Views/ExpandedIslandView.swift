import AppleMusic
import ClaudeCode
import FileShelf
import GitHub
import PowerSource
import SwiftUI

struct ExpandedIslandView: View {
    let model: IslandModel

    var body: some View {
        VStack(spacing: 0) {
            topBand
            IslandPager(pages: model.pages, page: model.page) { page in
                content(for: page)
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)
            .padding(.bottom, 16)
        }
    }

    private var topBand: some View {
        HStack(spacing: 0) {
            PageIndicatorBar(pages: model.pages, selection: model.page, unseenPages: model.unseenPages, onSelect: model.select)
                .frame(width: model.earWidth)
            Spacer(minLength: model.geometry.notchSize.width)
            topBandTrailing
                .frame(width: model.earWidth)
                .animation(.easeInOut(duration: 0.18), value: model.level)
                .animation(.easeInOut(duration: 0.18), value: model.batteryEvent)
                .animation(.easeInOut(duration: 0.18), value: model.accessoryNotice)
        }
        .frame(height: model.geometry.notchSize.height)
    }

    @ViewBuilder
    private var topBandTrailing: some View {
        if let level = model.level {
            HStack(spacing: 6) {
                Image(systemName: level.symbolName)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(.white)
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: 16)
                LevelBar(level: level.displayedLevel)
                    .frame(width: 48, height: 4)
            }
            .transition(.opacity)
        } else if let notice = model.accessoryNotice {
            HStack(spacing: 4) {
                Image(systemName: notice.symbolName)
                if let level = notice.battery?.headphones {
                    Text("\(level) %")
                        .monospacedDigit()
                }
            }
            .font(.system(size: 11, weight: .medium))
            .foregroundStyle(.white)
            .transition(.opacity)
        } else if let event = model.batteryEvent {
            HStack(spacing: 4) {
                Image(systemName: event.isLow ? "exclamationmark.triangle.fill" : "bolt.fill")
                    .foregroundStyle(event.isLow ? .red : .green)
                Text("\(event.status.percentage) %")
                    .monospacedDigit()
                    .foregroundStyle(.white)
            }
            .font(.system(size: 11, weight: .medium))
            .transition(.opacity)
        } else {
            Text(model.page.title)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.white.opacity(0.5))
                .lineLimit(1)
                .transition(.opacity)
        }
    }

    @ViewBuilder
    private func content(for page: IslandPage) -> some View {
        switch page {
        case .music:
            AppleMusicExpandedView(player: model.player, onArtworkEnlargedChange: model.artworkEnlargedChanged) {
                SoundOutputMenu(audioOutput: model.audioOutput, player: model.player)
            }
        case .claudeCode:
            ClaudeCodeExpandedView(monitor: model.claudeCode)
        case .github:
            GitHubExpandedView(monitor: model.gitHub)
        case .shelf:
            ShelfExpandedView(store: model.shelf)
        case .alerts:
            AlertHistoryView(alerts: model.alertHistory.alerts, onOpen: model.open, onClear: model.clearAlertHistory)
        }
    }
}
