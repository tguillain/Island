import AppleMusic
import ClaudeCode
import FileShelf
import GitHub
import SwiftUI

struct CompactIslandView: View {
    let model: IslandModel

    var body: some View {
        HStack(spacing: 0) {
            if model.showsCompactActivity {
                leading
                    .frame(width: model.earWidth)
                Spacer(minLength: model.geometry.notchSize.width)
                trailing
                    .frame(width: model.earWidth)
            }
        }
        .frame(height: model.geometry.notchSize.height)
    }

    @ViewBuilder
    private var leading: some View {
        if model.showsMusicActivity {
            AppleMusicCompactLeading(player: model.player)
        } else if model.showsClaudeCodeActivity {
            ClaudeCodeCompactLeading()
        }
    }

    private var trailing: some View {
        HStack(spacing: 8) {
            if model.showsClaudeCodeActivity {
                ClaudeCodeCompactIndicator(monitor: model.claudeCode)
            }
            if model.showsGitHubActivity {
                GitHubCompactIndicator(monitor: model.gitHub)
            }
            if model.showsShelfActivity {
                ShelfCompactIndicator(store: model.shelf)
            }
            if model.showsMusicActivity {
                AppleMusicCompactTrailing(player: model.player)
            }
        }
    }
}
