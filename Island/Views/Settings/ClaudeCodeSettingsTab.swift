import AppKit
import ClaudeCode
import SwiftUI

struct ClaudeCodeSettingsTab: View {
    @Bindable var settings: IslandSettings
    let hookSettingsURL: URL
    @State private var missingEvents: [String]
    @State private var copiedCommand: String?

    init(settings: IslandSettings, hookSettingsURL: URL) {
        self.settings = settings
        self.hookSettingsURL = hookSettingsURL
        _missingEvents = State(initialValue: ClaudeCodeHooks.missingEvents(settingsURL: hookSettingsURL))
    }

    var body: some View {
        SettingsPane {
            ModuleToggle(settings: settings, page: .claudeCode, isOn: \.showsClaudeCode)
            SettingsRow("Permission requests:") {
                Toggle("Answer from the island", isOn: $settings.answersPermissions)
                    .settingsLine()
            }
            .disabled(!settings.showsClaudeCode)
            SettingsRow("Wait for an answer:") {
                Picker("Wait for an answer", selection: $settings.permissionTimeoutSeconds) {
                    ForEach(IslandSettings.permissionTimeoutChoices, id: \.self) { seconds in
                        Text(seconds < 60 ? "\(seconds) seconds" : (seconds == 60 ? "1 minute" : "\(seconds / 60) minutes")).tag(seconds)
                    }
                }
                .settingsPicker()
                Text("With no answer in time, Claude Code asks you as usual.")
                    .settingsNote()
            }
            .disabled(!settings.showsClaudeCode || !settings.answersPermissions)
            Divider()
            SettingsRow("Hooks:") {
                hookRow(
                    title: "Events",
                    isInstalled: missingEvents.allSatisfy { $0 == ClaudeCodeHooks.permissionEvent },
                    command: ClaudeCodeHooks.command
                )
                hookRow(
                    title: "Permissions",
                    isInstalled: !missingEvents.contains(ClaudeCodeHooks.permissionEvent),
                    command: ClaudeCodeHooks.permissionCommand
                )
                if let explanation {
                    Text(explanation)
                        .settingsNote()
                }
                Button("Check Again") {
                    missingEvents = ClaudeCodeHooks.missingEvents(settingsURL: hookSettingsURL)
                }
                .padding(.top, 6)
            }
        }
    }

    private func hookRow(title: String, isInstalled: Bool, command: String) -> some View {
        HStack(spacing: 7) {
            Image(systemName: isInstalled ? "checkmark" : "exclamationmark.triangle")
                .foregroundStyle(isInstalled ? .primary : Color.red)
                .frame(width: 16)
                .accessibilityHidden(true)
            Text(title) + Text(isInstalled ? " installed" : " missing").foregroundStyle(.secondary)
            Spacer()
            Button(copiedCommand == command ? "Copied" : "Copy Command") {
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(command, forType: .string)
                copiedCommand = command
            }
            .help(command)
            .accessibilityLabel("Copy the \(title.lowercased()) command")
        }
        .frame(width: 362)
        .settingsLine()
    }

    private var explanation: String? {
        let missingSessionEvents = missingEvents.filter { $0 != ClaudeCodeHooks.permissionEvent }
        if !missingSessionEvents.isEmpty {
            return "Add the command to the \(missingSessionEvents.joined(separator: ", ")) hooks in ~/.claude/settings.json, with the matcher * for PreToolUse and PostToolUse."
        }
        if missingEvents.contains(ClaudeCodeHooks.permissionEvent) {
            return "Add the command to the PermissionRequest hook in ~/.claude/settings.json, with the matcher *. Until then, requests stay in Terminal."
        }
        return nil
    }
}
