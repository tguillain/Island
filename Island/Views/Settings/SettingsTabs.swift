import FileShelf
import GitHub
import MediaKeys
import SelfUpdate
import SwiftUI

@MainActor
enum SettingsTabs {
    static let width: CGFloat = 480

    static func make(
        settings: IslandSettings,
        launchAtLogin: LaunchAtLogin,
        accessibility: AccessibilityAccess,
        updater: SelfUpdater?,
        gitHub: GitHubMonitor,
        shelf: ShelfStore
    ) -> [SettingsTab] {
        [
            SettingsTab(title: "General", symbolName: "gearshape") {
                GeneralSettingsTab(
                    settings: settings,
                    launchAtLogin: launchAtLogin,
                    accessibility: accessibility,
                    updater: updater
                ).settingsPane()
            },
            SettingsTab(title: IslandPage.music.title, symbolName: IslandPage.music.symbolName) {
                AppleMusicSettingsTab(settings: settings).settingsPane()
            },
            SettingsTab(title: IslandPage.claudeCode.title, symbolName: IslandPage.claudeCode.symbolName) {
                ClaudeCodeSettingsTab(settings: settings).settingsPane()
            },
            SettingsTab(title: IslandPage.github.title, symbolName: IslandPage.github.symbolName) {
                GitHubSettingsTab(settings: settings, gitHub: gitHub).settingsPane()
            },
            SettingsTab(title: IslandPage.shelf.title, symbolName: IslandPage.shelf.symbolName) {
                ShelfSettingsTab(settings: settings, shelf: shelf).settingsPane()
            },
        ]
    }
}

private extension View {
    func settingsPane() -> some View {
        formStyle(.grouped)
            .scrollDisabled(true)
            .frame(width: SettingsTabs.width)
            .fixedSize(horizontal: false, vertical: true)
    }
}

struct ModuleToggle: View {
    @Bindable var settings: IslandSettings
    let page: IslandPage
    let isOn: ReferenceWritableKeyPath<IslandSettings, Bool>

    var body: some View {
        Toggle("Show \(page.title) in the island", isOn: $settings[dynamicMember: isOn])
            .disabled(settings.isLastEnabled(page))
            .help(settings.isLastEnabled(page) ? "Keep at least one module on" : "")
    }
}
