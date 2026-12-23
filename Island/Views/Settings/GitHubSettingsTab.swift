import GitHub
import SwiftUI

struct GitHubSettingsTab: View {
    @Bindable var settings: IslandSettings
    let gitHub: GitHubMonitor

    var body: some View {
        SettingsPane {
            ModuleToggle(settings: settings, page: .github, isOn: \.showsGitHub)
            Group {
                SettingsRow("Refresh every:") {
                    Picker("Refresh every", selection: $settings.gitHubRefreshSeconds) {
                        ForEach(IslandSettings.gitHubRefreshChoices, id: \.self) { seconds in
                            Text(Self.label(forSeconds: seconds)).tag(seconds)
                        }
                    }
                    .settingsPicker()
                    Text("It checks every 20 seconds while CI is running.")
                        .settingsNote()
                }
                Divider()
                SettingsRow("Pull requests:") {
                    HStack(spacing: 10) {
                        Text(statusText)
                        Button("Refresh Now", action: gitHub.refreshNow)
                    }
                    .settingsLine()
                    Text("Island reads your open pull requests and review requests through the GitHub CLI (gh).")
                        .settingsNote()
                }
            }
            .disabled(!settings.showsGitHub)
        }
    }

    private var statusText: String {
        switch gitHub.availability {
        case .loading:
            "Loading…"
        case .ready:
            gitHub.pullRequests.count == 1 ? "1 pull request" : "\(gitHub.pullRequests.count) pull requests"
        case .unavailable(let problem):
            problem.title
        }
    }

    private static func label(forSeconds seconds: Int) -> String {
        seconds < 60 ? "\(seconds) seconds" : (seconds == 60 ? "1 minute" : "\(seconds / 60) minutes")
    }
}
