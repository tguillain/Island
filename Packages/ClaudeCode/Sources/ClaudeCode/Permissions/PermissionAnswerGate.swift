import Foundation

/// Keeps a request that has just appeared from taking a click meant for the one before it:
/// it can be answered after a short moment, once nothing is being pressed.
public struct PermissionAnswerGate: Sendable, Equatable {
    public static let delay: TimeInterval = 0.7

    private let shownAt: Date
    public private(set) var isOpen = false

    public init(shownAt: Date) {
        self.shownAt = shownAt
    }

    /// Once open, it stays open: a press that starts on a live button must reach it.
    public mutating func update(now: Date, isPressing: Bool) {
        if !isPressing, now.timeIntervalSince(shownAt) >= Self.delay {
            isOpen = true
        }
    }
}
