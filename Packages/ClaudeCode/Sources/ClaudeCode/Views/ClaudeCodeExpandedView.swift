import SwiftUI

public struct ClaudeCodeExpandedView: View {
    private static let visibleSessionCount = 3

    private let monitor: ClaudeCodeMonitor

    public init(monitor: ClaudeCodeMonitor) {
        self.monitor = monitor
    }

    public var body: some View {
        if monitor.sessions.isEmpty {
            empty
        } else {
            TimelineView(.periodic(from: .now, by: 30)) { context in
                VStack(spacing: 0) {
                    ForEach(Array(monitor.sessions.prefix(Self.visibleSessionCount).enumerated()), id: \.element.id) { index, session in
                        if index > 0 {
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
