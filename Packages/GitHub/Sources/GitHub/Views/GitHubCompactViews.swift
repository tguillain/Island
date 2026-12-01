import SwiftUI

public struct GitHubCompactIndicator: View {
    private let monitor: GitHubMonitor

    public init(monitor: GitHubMonitor) {
        self.monitor = monitor
    }

    public var body: some View {
        if let headline = monitor.headline {
            HStack(spacing: 3) {
                Image(systemName: "arrow.triangle.pull")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.white)
                Circle()
                    .fill(GitHubPalette.color(for: headline))
                    .frame(width: 6, height: 6)
                    .phaseAnimator([1.0, 0.35]) { dot, opacity in
                        dot.opacity(headline == .running ? opacity : 1)
                    } animation: { _ in
                        .easeInOut(duration: 0.6)
                    }
            }
        }
    }
}

public extension GitHubAlert {
    var symbolName: String {
        switch kind {
        case .ciFailed:
            "xmark"
        case .ciPassed:
            "checkmark"
        case .reviewRequested:
            "eye"
        }
    }

    var tint: Color {
        switch kind {
        case .ciFailed:
            GitHubPalette.failing
        case .ciPassed:
            GitHubPalette.passing
        case .reviewRequested:
            GitHubPalette.review
        }
    }

    var message: String {
        switch kind {
        case .ciFailed:
            "CI failed · \(pullRequestTitle)"
        case .ciPassed:
            "Checks passed · \(pullRequestTitle)"
        case .reviewRequested:
            "Review requested · \(pullRequestTitle)"
        }
    }
}
