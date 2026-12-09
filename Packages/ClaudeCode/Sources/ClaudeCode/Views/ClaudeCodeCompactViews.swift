import SwiftUI

public struct ClaudeCodeCompactIndicator: View {
    private let monitor: ClaudeCodeMonitor

    public init(monitor: ClaudeCodeMonitor) {
        self.monitor = monitor
    }

    public var body: some View {
        switch monitor.headline {
        case .needsInput:
            Image(systemName: "hand.raised.fill")
                .font(.system(size: 12))
                .foregroundStyle(ClaudeCodePalette.attention)
                .symbolEffect(.pulse)
        case .working:
            TimelineView(.animation) { context in
                Image(systemName: "asterisk")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(ClaudeCodePalette.clay)
                    .rotationEffect(.degrees(rotation(at: context.date)))
            }
        case nil:
            EmptyView()
        }
    }

    private func rotation(at date: Date) -> Double {
        (date.timeIntervalSinceReferenceDate * 120).truncatingRemainder(dividingBy: 360)
    }
}

public struct ClaudeCodeCompactLeading: View {
    public init() {}

    public var body: some View {
        Image(systemName: "terminal")
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(ClaudeCodePalette.clay)
    }
}

public extension ClaudeCodeAlert {
    var symbolName: String {
        switch kind {
        case .needsInput:
            "hand.raised.fill"
        case .finished:
            "checkmark"
        case .failed:
            "xmark"
        }
    }

    var tint: Color {
        switch kind {
        case .needsInput:
            ClaudeCodePalette.attention
        case .finished:
            ClaudeCodePalette.finished
        case .failed:
            ClaudeCodePalette.failed
        }
    }
}
