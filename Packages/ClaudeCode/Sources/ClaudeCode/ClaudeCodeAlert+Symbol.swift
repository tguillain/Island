public extension ClaudeCodeAlert {
    var symbolName: String {
        switch kind {
        case .needsInput:
            "hand.raised"
        case .finished:
            "checkmark"
        case .failed:
            "xmark.circle"
        }
    }
}
