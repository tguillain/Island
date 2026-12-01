import SwiftUI

struct SessionRow: View {
    let session: ClaudeCodeSession
    let now: Date

    var body: some View {
        HStack(spacing: 10) {
            statusDot
            VStack(alignment: .leading, spacing: 1) {
                Text(session.projectName)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white)
                Text(session.status.summary)
                    .font(.system(size: 12))
                    .foregroundStyle(ClaudeCodePalette.secondaryText)
            }
            .lineLimit(1)
            Spacer(minLength: 8)
            Text(ElapsedTimeLabel.text(since: session.lastActivity, now: now))
                .font(.system(size: 11).monospacedDigit())
                .foregroundStyle(ClaudeCodePalette.tertiaryText)
        }
        .padding(.vertical, 5)
    }

    private var statusDot: some View {
        Circle()
            .fill(ClaudeCodePalette.color(for: session.status))
            .frame(width: 8, height: 8)
            .phaseAnimator([1.0, 0.35]) { dot, opacity in
                dot.opacity(session.status.isActive ? opacity : 1)
            } animation: { _ in
                .easeInOut(duration: 0.6)
            }
    }
}
