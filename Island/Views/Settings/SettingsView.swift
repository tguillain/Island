import GitHub
import SwiftUI

struct SettingsView: View {
    let settings: IslandSettings
    let launchAtLogin: LaunchAtLogin
    let gitHub: GitHubMonitor

    var body: some View {
        TabView {
            GeneralSettingsTab(settings: settings, launchAtLogin: launchAtLogin)
                .tabItem { Label("General", systemImage: "gearshape") }
            AppleMusicSettingsTab(settings: settings)
                .tabItem { Label(IslandPage.music.title, systemImage: IslandPage.music.symbolName) }
            ClaudeCodeSettingsTab(settings: settings)
                .tabItem { Label(IslandPage.claudeCode.title, systemImage: IslandPage.claudeCode.symbolName) }
            GitHubSettingsTab(settings: settings, gitHub: gitHub)
                .tabItem { Label(IslandPage.github.title, systemImage: IslandPage.github.symbolName) }
        }
        .frame(width: 480)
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
