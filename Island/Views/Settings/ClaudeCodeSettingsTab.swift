import AppKit
import ClaudeCode
import SwiftUI

struct ClaudeCodeSettingsTab: View {
    let settings: IslandSettings
    @State private var missingEvents = ClaudeCodeHooks.missingEvents()
    @State private var didCopy = false

    var body: some View {
        Form {
            Section {
                ModuleToggle(settings: settings, page: .claudeCode, isOn: \.showsClaudeCode)
            }
            Section {
                LabeledContent("Status") {
                    Label(statusText, systemImage: missingEvents.isEmpty ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                        .foregroundStyle(missingEvents.isEmpty ? .green : .orange)
                }
                Text(ClaudeCodeHooks.command)
                    .font(.system(size: 11, design: .monospaced))
                    .textSelection(.enabled)
                    .foregroundStyle(.secondary)
                HStack {
                    Button(didCopy ? "Copied" : "Copy command", action: copyCommand)
                    Button("Check again") {
                        missingEvents = ClaudeCodeHooks.missingEvents()
                    }
                }
            } header: {
                Text("Hooks")
            } footer: {
                Text("Add the command to these hooks in ~/.claude/settings.json: \(ClaudeCodeHooks.events.joined(separator: ", ")). Use the matcher * for PreToolUse and PostToolUse.")
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }

    private var statusText: String {
        if missingEvents.isEmpty {
            return "Installed for all \(ClaudeCodeHooks.events.count) events"
        }
        if missingEvents.count == ClaudeCodeHooks.events.count {
            return "Not installed"
        }
        return "Missing: \(missingEvents.joined(separator: ", "))"
    }

    private func copyCommand() {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(ClaudeCodeHooks.command, forType: .string)
        didCopy = true
    }
}
