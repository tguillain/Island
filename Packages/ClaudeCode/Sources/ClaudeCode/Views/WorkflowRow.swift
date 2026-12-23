import IslandUI
import SwiftUI

/// A workflow Kōbō runs: its project and name, the step it is at, and one segment per step.
struct WorkflowRow: View {
    let workflow: KoboWorkflowRun
    let now: Date
    let onSelect: () -> Void

    var body: some View {
        IslandRow(
            title: "\(workflow.projectName) · \(workflow.workflowName)",
            subtitle: workflow.summary,
            isHighlighted: workflow.status == .needsYou,
            onSelect: onSelect
        ) {
            Image(systemName: symbolName)
                .foregroundStyle(workflow.status == .needsYou ? IslandTheme.primary : IslandTheme.secondary)
        } detail: { isHovered in
            HStack(spacing: 12) {
                if workflow.status.isActive, let index = workflow.stepIndex, let count = workflow.stepCount, count > 0 {
                    StepSegments(current: index, count: count)
                }
                RowTime(date: workflow.lastActivity, now: now, isHovered: isHovered)
            }
        } accessory: {
            EmptyView()
        }
        .help("Open in Kōbō")
    }

    private var symbolName: String {
        switch workflow.status {
        case .running:
            "flowchart"
        case .needsYou:
            "hand.raised"
        case .finished:
            "checkmark"
        case .failed:
            "xmark.circle"
        case .stopped:
            "stop.circle"
        }
    }
}

private struct StepSegments: View {
    private static let spacing: CGFloat = 3
    private static let widestSegment: CGFloat = 14
    private static let maximumWidth: CGFloat = 96

    let current: Int
    let count: Int

    var body: some View {
        let shown = min(count, 24)
        let width = min(Self.widestSegment, (Self.maximumWidth - Self.spacing * CGFloat(shown - 1)) / CGFloat(shown))
        HStack(spacing: Self.spacing) {
            ForEach(1...shown, id: \.self) { step in
                Capsule()
                    .fill(step <= current ? IslandTheme.primary : IslandTheme.meterTrack)
                    .frame(width: max(width, 1), height: 4)
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Step \(current) of \(count)")
    }
}
