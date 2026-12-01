import AppKit
import ClaudeCode
import SwiftUI

struct ClaudeCodeSettingsTab: View {
    @Bindable var settings: IslandSettings
    @State private var missingEvents = ClaudeCodeHooks.missingEvents()
    @State private var copiedCommand: String?

    var body: some View {
        Form {
            Section {
                ModuleToggle(settings: settings, page: .claudeCode, isOn: \.showsClaudeCode)
            }
            Section {
                Toggle("Answer permission requests in the island", isOn: $settings.answersPermissions)
                Picker("Wait for an answer", selection: $settings.permissionTimeoutSeconds) {
                    ForEach(IslandSettings.permissionTimeoutChoices, id: \.self) { seconds in
                        Text(seconds < 60 ? "\(seconds) seconds" : (seconds == 60 ? "1 minute" : "\(seconds / 60) minutes")).tag(seconds)
                    }
                }
                .disabled(!settings.answersPermissions)
            } header: {
                Text("Permissions")
            } footer: {
                Text("Allow or Deny answers Claude Code directly. With no answer in time, or with Answer in app, Claude Code asks you as usual.")
                    .foregroundStyle(.secondary)
            }
            .disabled(!settings.showsClaudeCode)
            Section {
                LabeledContent("Status") {
                    Label(statusText, systemImage: missingEvents.isEmpty ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                        .foregroundStyle(missingEvents.isEmpty ? .green : .orange)
                }
                commandRow(title: "Events", events: ClaudeCodeHooks.events, command: ClaudeCodeHooks.command)
                commandRow(title: "Permissions", events: [ClaudeCodeHooks.permissionEvent], command: ClaudeCodeHooks.permissionCommand)
                Button("Check again") {
                    missingEvents = ClaudeCodeHooks.missingEvents()
                }
            } header: {
                Text("Hooks")
            } footer: {
                Text("Add each command to its hooks in ~/.claude/settings.json, with the matcher * for PreToolUse, PostToolUse and PermissionRequest.")
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func commandRow(title: String, events: [String], command: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                Spacer()
                Button(copiedCommand == command ? "Copied" : "Copy command") {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(command, forType: .string)
                    copiedCommand = command
                }
            }
            Text(events.joined(separator: ", "))
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
            Text(command)
                .font(.system(size: 11, design: .monospaced))
                .textSelection(.enabled)
                .foregroundStyle(.secondary)
        }
    }

    private var statusText: String {
        if missingEvents.isEmpty {
            return "Installed for all \(ClaudeCodeHooks.allEvents.count) events"
        }
        if missingEvents.count == ClaudeCodeHooks.allEvents.count {
            return "Not installed or out of date"
        }
        return "Missing: \(missingEvents.joined(separator: ", "))"
    }
}
