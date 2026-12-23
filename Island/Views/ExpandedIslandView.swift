import AppleMusic
import ClaudeCode
import FileShelf
import GitHub
import IslandUI
import SwiftUI

struct ExpandedIslandView: View {
    let model: IslandModel

    var body: some View {
        VStack(spacing: 0) {
            IslandTopBand(model: model) {
                PageIndicatorBar(pages: model.pages, selection: model.page, unseenPages: model.unseenPages, onSelect: model.select)
            } trailing: {
                PageValueView(model: model)
                    .animation(.easeInOut(duration: 0.18), value: model.level)
                    .animation(.easeInOut(duration: 0.18), value: model.batteryEvent)
                    .animation(.easeInOut(duration: 0.18), value: model.accessoryNotice)
            }
            IslandPager(model: model) { page in
                content(for: page)
            }
        }
    }

    @ViewBuilder
    private func content(for page: IslandPage) -> some View {
        switch page {
        case .music:
            AppleMusicExpandedView(player: model.player) {
                SoundOutputMenu(audioOutput: model.audioOutput, player: model.player)
            }
        case .claudeCode:
            ClaudeCodeExpandedView(monitor: model.claudeCode, hookSettingsURL: model.hookSettingsURL)
        case .github:
            GitHubExpandedView(monitor: model.gitHub)
        case .shelf:
            ShelfExpandedView(store: model.shelf)
        case .alerts:
            AlertHistoryView(alerts: model.alertHistory.alerts, onOpen: model.open)
        }
    }
}
