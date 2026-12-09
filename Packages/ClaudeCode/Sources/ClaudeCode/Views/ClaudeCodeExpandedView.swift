import SwiftUI

public struct ClaudeCodeExpandedView: View {
    private static let visibleSessionCount = 3

    private let monitor: ClaudeCodeMonitor

    public init(monitor: ClaudeCodeMonitor) {
        self.monitor = monitor
    }

    public var body: some View {
        if monitor.sessions.isEmpty && monitor.workflows.isEmpty {
            empty
        } else {
            TimelineView(.periodic(from: .now, by: 30)) { context in
                let workflows = Array(monitor.workflows.prefix(Self.visibleSessionCount))
                let sessions = Array(monitor.sessions.prefix(Self.visibleSessionCount - workflows.count))
                VStack(spacing: 0) {
                    ForEach(Array(workflows.enumerated()), id: \.element.id) { index, workflow in
                        if index > 0 {
                            ClaudeCodePalette.divider.frame(height: 0.5)
                        }
                        WorkflowRow(workflow: workflow, now: context.date) { monitor.open(workflow) }
                    }
                    ForEach(Array(sessions.enumerated()), id: \.element.id) { index, session in
                        if index > 0 || !workflows.isEmpty {
                            ClaudeCodePalette.divider.frame(height: 0.5)
                        }
                        SessionRow(session: session, now: context.date, onSelect: monitor.canFocus(session) ? { monitor.focus(session) } : nil)
                    }
                    Spacer(minLength: 0)
                }
            }
        }
    }

    private var empty: some View {
        VStack(spacing: 8) {
            Image(systemName: "terminal")
                .font(.system(size: 22))
            Text("No Claude Code sessions yet")
                .font(.system(size: 13))
        }
        .foregroundStyle(ClaudeCodePalette.tertiaryText)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
