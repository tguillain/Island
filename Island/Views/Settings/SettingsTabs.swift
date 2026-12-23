import ClaudeCode
import FileShelf
import GitHub
import MediaKeys
import SelfUpdate
import SwiftUI

@MainActor
enum SettingsTabs {
    static let width: CGFloat = 640

    static func make(
        settings: IslandSettings,
        launchAtLogin: LaunchAtLogin,
        accessibility: AccessibilityAccess,
        updater: SelfUpdater?,
        gitHub: GitHubMonitor,
        shelf: ShelfStore,
        hookSettingsURL: URL = ClaudeCodeHooks.userSettingsURL
    ) -> [SettingsTab] {
        [
            SettingsTab(title: "General", symbolName: "gearshape") {
                GeneralSettingsTab(
                    settings: settings,
                    launchAtLogin: launchAtLogin,
                    accessibility: accessibility,
                    updater: updater
                )
            },
            SettingsTab(title: "Pages", symbolName: "rectangle.split.3x1") {
                PagesSettingsTab(settings: settings)
            },
            SettingsTab(title: IslandPage.alerts.title, symbolName: IslandPage.alerts.symbolName) {
                AlertsSettingsTab(settings: settings)
            },
            SettingsTab(title: IslandPage.music.title, symbolName: IslandPage.music.symbolName) {
                AppleMusicSettingsTab(settings: settings)
            },
            SettingsTab(title: IslandPage.claudeCode.title, symbolName: IslandPage.claudeCode.symbolName) {
                ClaudeCodeSettingsTab(settings: settings, hookSettingsURL: hookSettingsURL)
            },
            SettingsTab(title: IslandPage.github.title, symbolName: IslandPage.github.symbolName) {
                GitHubSettingsTab(settings: settings, gitHub: gitHub)
            },
            SettingsTab(title: IslandPage.shelf.title, symbolName: IslandPage.shelf.symbolName) {
                ShelfSettingsTab(settings: settings, shelf: shelf)
            },
        ]
    }
}

struct ModuleToggle: View {
    @Bindable var settings: IslandSettings
    let page: IslandPage
    let isOn: ReferenceWritableKeyPath<IslandSettings, Bool>

    var body: some View {
        SettingsRow("Page:") {
            Toggle("Show \(page.title) in the island", isOn: $settings[dynamicMember: isOn])
                .disabled(settings.isLastEnabled(page))
                .help(settings.isLastEnabled(page) ? "Keep at least one module on" : "")
                .settingsLine()
        }
    }
}
