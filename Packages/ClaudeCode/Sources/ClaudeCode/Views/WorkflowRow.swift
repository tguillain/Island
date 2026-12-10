import SwiftUI

/// A workflow Kōbō runs: its project and name, the step it is at, and how far along it is.
struct WorkflowRow: View {
    let workflow: KoboWorkflowRun
    let now: Date
    let onSelect: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 10) {
                Image(systemName: "point.3.connected.trianglepath.dotted")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(ClaudeCodePalette.color(for: workflow.status))
                    .frame(width: ClaudeCodePalette.statusColumnWidth)
                    .phaseAnimator([1.0, 0.35]) { icon, opacity in
                        icon.opacity(workflow.status.isActive ? opacity : 1)
                    } animation: { _ in
                        .easeInOut(duration: 0.6)
                    }
                VStack(alignment: .leading, spacing: 3) {
                    Text("\(workflow.projectName) · \(workflow.workflowName)")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.white)
                    Text(workflow.summary)
                        .font(.system(size: 12))
                        .foregroundStyle(ClaudeCodePalette.secondaryText)
                    if workflow.status.isActive, let index = workflow.stepIndex, let count = workflow.stepCount, count > 0 {
                        ProgressView(value: Double(max(index - 1, 0)), total: Double(count))
                            .progressViewStyle(.linear)
                            .tint(ClaudeCodePalette.color(for: workflow.status))
                            .controlSize(.mini)
                            .frame(maxWidth: 160)
                    }
                }
                .lineLimit(1)
                Spacer(minLength: 8)
                if isHovered {
                    Image(systemName: "arrow.up.forward.app")
                        .font(.system(size: 12))
                        .foregroundStyle(ClaudeCodePalette.secondaryText)
                } else {
                    Text(ElapsedTimeLabel.text(since: workflow.lastActivity, now: now))
                        .font(.system(size: 11).monospacedDigit())
                        .foregroundStyle(ClaudeCodePalette.tertiaryText)
                }
            }
            .padding(.vertical, 5)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
        .help("Open in Kōbō")
    }
}
