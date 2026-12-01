import GitHub
import SwiftUI

struct GitHubSettingsTab: View {
    @Bindable var settings: IslandSettings
    let gitHub: GitHubMonitor

    var body: some View {
        Form {
            Section {
                ModuleToggle(settings: settings, page: .github, isOn: \.showsGitHub)
            }
            Section {
                Picker("Refresh every", selection: $settings.gitHubRefreshSeconds) {
                    ForEach(IslandSettings.gitHubRefreshChoices, id: \.self) { seconds in
                        Text(Self.label(forSeconds: seconds)).tag(seconds)
                    }
                }
                LabeledContent("Status") {
                    Text(statusText)
                        .foregroundStyle(.secondary)
                }
                Button("Refresh now", action: gitHub.refreshNow)
            } header: {
                Text("Pull requests")
            } footer: {
                Text("Island reads your open pull requests and review requests through the GitHub CLI (gh). It checks every 20 seconds while CI is running.")
                    .foregroundStyle(.secondary)
            }
            .disabled(!settings.showsGitHub)
        }
        .formStyle(.grouped)
    }

    private var statusText: String {
        switch gitHub.availability {
        case .loading:
            "Loading…"
        case .ready:
            gitHub.pullRequests.count == 1 ? "1 pull request" : "\(gitHub.pullRequests.count) pull requests"
        case .unavailable(let message):
            message
        }
    }

    private static func label(forSeconds seconds: Int) -> String {
        seconds < 60 ? "\(seconds) seconds" : (seconds == 60 ? "1 minute" : "\(seconds / 60) minutes")
    }
}
