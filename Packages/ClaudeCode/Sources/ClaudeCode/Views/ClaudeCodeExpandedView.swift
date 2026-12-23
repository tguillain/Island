import IslandUI
import SwiftUI

public struct ClaudeCodeExpandedView: View {
    private let monitor: ClaudeCodeMonitor
    private let hookSettingsURL: URL

    public init(monitor: ClaudeCodeMonitor, hookSettingsURL: URL = ClaudeCodeHooks.userSettingsURL) {
        self.monitor = monitor
        self.hookSettingsURL = hookSettingsURL
    }

    public var body: some View {
        if monitor.sessions.isEmpty && monitor.workflows.isEmpty {
            ClaudeCodeEmptyView(hookSettingsURL: hookSettingsURL)
        } else {
            TimelineView(.periodic(from: .now, by: 30)) { context in
                let entries = ClaudeCodeEntry.ranked(sessions: monitor.sessions, workflows: monitor.workflows)
                IslandRowList(count: entries.count) {
                    ForEach(entries) { entry in
                        row(for: entry, now: context.date)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func row(for entry: ClaudeCodeEntry, now: Date) -> some View {
        switch entry {
        case .session(let session):
            SessionRow(
                session: session,
                now: now,
                hostName: monitor.hostName(session.hostBundleIdentifier),
                onSelect: monitor.canFocus(session) ? { monitor.focus(session) } : nil
            )
        case .workflow(let workflow):
            WorkflowRow(workflow: workflow, now: now) { monitor.open(workflow) }
        }
    }
}

private struct ClaudeCodeEmptyView: View {
    let hookSettingsURL: URL

    @State private var needsHooks = false
    @State private var isCopied = false

    var body: some View {
        IslandEmptyState(
            title: "No Claude Code sessions",
            message: needsHooks ? "Add the hook command, then start a session." : "Start a session and it shows up here.",
            buttonTitle: needsHooks ? (isCopied ? "Copied" : "Copy Command") : nil
        ) {
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(ClaudeCodeHooks.command, forType: .string)
            isCopied = true
        }
        .onAppear {
            needsHooks = ClaudeCodeHooks.missingEvents(settingsURL: hookSettingsURL)
                .contains { $0 != ClaudeCodeHooks.permissionEvent }
        }
    }
}
