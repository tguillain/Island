import SwiftUI

enum GitHubPalette {
    static let failing = Color(red: 0.89, green: 0.29, blue: 0.29)
    static let running = Color(red: 0.94, green: 0.62, blue: 0.15)
    static let passing = Color(red: 0.36, green: 0.79, blue: 0.65)
    static let review = Color(red: 0.52, green: 0.72, blue: 0.92)
    static let neutral = Color.white.opacity(0.35)
    static let secondaryText = Color.white.opacity(0.6)
    static let tertiaryText = Color.white.opacity(0.45)
    static let divider = Color.white.opacity(0.12)

    static func color(for pullRequest: PullRequestSummary) -> Color {
        switch (pullRequest.role, pullRequest.ciState) {
        case (.reviewRequested, _):
            review
        case (.authored, .failing):
            failing
        case (.authored, .running):
            running
        case (.authored, .passing):
            passing
        case (.authored, .none):
            neutral
        }
    }

    static func color(for headline: GitHubHeadline) -> Color {
        switch headline {
        case .failing:
            failing
        case .running:
            running
        case .reviewRequested:
            review
        }
    }
}
