import CoreGraphics

/// Where the pointer stands for the island.
public struct PointerState: Equatable, Sendable {
    /// The island stays open.
    public let isInside: Bool
    /// The island's window takes clicks and scrolls, rather than what is under it.
    public let takesMouse: Bool

    public init(isInside: Bool, takesMouse: Bool) {
        self.isInside = isInside
        self.takesMouse = takesMouse
    }

    public static let outside = PointerState(isInside: false, takesMouse: false)
}

/// Says whether the pointer is over the island. When the island shrinks under the pointer, the
/// area it covered keeps the island open until the pointer reaches the new island or leaves that
/// area. A pointer that has not moved can go on swiping there; once it moves, the area is left to
/// the windows underneath.
public struct PointerHold: Equatable, Sendable {
    /// How far a resting pointer may wander, as fingers land on a trackpad to swipe.
    static let stillness: CGFloat = 8

    private var held: CGRect?
    private var anchor = CGPoint.zero
    private var hasMoved = false

    public init() {}

    public mutating func hold(_ area: CGRect, pointer: CGPoint) {
        held = held?.union(area) ?? area
        anchor = pointer
        hasMoved = false
    }

    public mutating func release() {
        held = nil
    }

    /// Whether the point is on the area the island has left.
    public func isOnFreedArea(_ point: CGPoint, drawn: [CGRect]) -> Bool {
        guard let held else {
            return false
        }
        return Self.covers(held, point) && !drawn.contains { Self.covers($0, point) }
    }

    /// `drawn` are the shapes on screen: nothing between them takes the pointer.
    public mutating func state(at point: CGPoint, drawn: [CGRect]) -> PointerState {
        if drawn.contains(where: { Self.covers($0, point) }) {
            held = nil
            return PointerState(isInside: true, takesMouse: true)
        }
        if let held, Self.covers(held, point) {
            if hypot(point.x - anchor.x, point.y - anchor.y) > Self.stillness {
                hasMoved = true
            }
            return PointerState(isInside: true, takesMouse: !hasMoved)
        }
        held = nil
        return .outside
    }

    private static func covers(_ rect: CGRect, _ point: CGPoint) -> Bool {
        // The top edge of the screen belongs to the island.
        rect.insetBy(dx: 0, dy: -1).contains(point)
    }
}
