import SwiftUI

enum ClaudeCodePalette {
    static let clay = Color(red: 0.85, green: 0.47, blue: 0.34)
    static let attention = Color(red: 0.94, green: 0.62, blue: 0.15)
    static let finished = Color(red: 0.36, green: 0.79, blue: 0.65)
    static let failed = Color(red: 1.0, green: 0.42, blue: 0.4)
    static let idle = Color.white.opacity(0.3)
    static let secondaryText = Color.white.opacity(0.6)
    static let tertiaryText = Color.white.opacity(0.45)
    static let divider = Color.white.opacity(0.12)
    static let statusColumnWidth: CGFloat = 14

    static func color(for status: KoboWorkflowRun.Status) -> Color {
        switch status {
        case .running:
            clay
        case .needsYou:
            attention
        case .finished:
            finished
        case .failed:
            failed
        case .stopped:
            idle
        }
    }

    static func color(for status: SessionStatus) -> Color {
        switch status {
        case .idle:
            idle
        case .working:
            clay
        case .needsInput:
            attention
        case .finished:
            finished
        }
    }
}
