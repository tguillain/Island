import AppleMusic
import ClaudeCode
import FileShelf
import GitHub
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
            Text(model.page.title)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.white.opacity(0.5))
                .lineLimit(1)
                .frame(width: model.earWidth)
        }
        .frame(height: model.geometry.notchSize.height)
    }

    @ViewBuilder
    private func content(for page: IslandPage) -> some View {
        switch page {
        case .music:
            AppleMusicExpandedView(player: model.player) {
                SoundOutputMenu(audioOutput: model.audioOutput, player: model.player)
            }
        case .claudeCode:
            ClaudeCodeExpandedView(monitor: model.claudeCode)
        case .github:
            GitHubExpandedView(monitor: model.gitHub)
        case .shelf:
            ShelfExpandedView(store: model.shelf)
        }
    }
}
