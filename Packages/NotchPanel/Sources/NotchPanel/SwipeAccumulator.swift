import CoreGraphics

public enum SwipeDirection: Sendable, Equatable {
    case previous
    case next
}

public struct SwipeAccumulator: Sendable {
    public let threshold: CGFloat
    private var accumulatedDeltaX: CGFloat = 0
    private var hasFired = false

    public init(threshold: CGFloat = 40) {
        self.threshold = threshold
    }

    public mutating func beginGesture() {
        accumulatedDeltaX = 0
        hasFired = false
    }

    public mutating func consume(fingerDeltaX: CGFloat, deltaY: CGFloat) -> SwipeDirection? {
        guard !hasFired, abs(fingerDeltaX) > abs(deltaY) else {
            return nil
        }
        accumulatedDeltaX += fingerDeltaX
        guard abs(accumulatedDeltaX) >= threshold else {
            return nil
        }
        hasFired = true
        return accumulatedDeltaX < 0 ? .next : .previous
    }
}
