import AppKit

@MainActor
public final class ScrollSwipeMonitor {
    private let isEnabled: @MainActor () -> Bool
    private let onSwipe: @MainActor (SwipeDirection) -> Void
    private var accumulator: SwipeAccumulator
    private var monitor: Any?

    public init(
        threshold: CGFloat = 40,
        isEnabled: @escaping @MainActor () -> Bool,
        onSwipe: @escaping @MainActor (SwipeDirection) -> Void
    ) {
        self.accumulator = SwipeAccumulator(threshold: threshold)
        self.isEnabled = isEnabled
        self.onSwipe = onSwipe
    }

    public func start() {
        monitor = NSEvent.addLocalMonitorForEvents(matching: .scrollWheel) { [weak self] event in
            MainActor.assumeIsolated { self?.handle(event) }
            return event
        }
    }

    public func stop() {
        if let monitor {
            NSEvent.removeMonitor(monitor)
        }
        monitor = nil
    }

    private func handle(_ event: NSEvent) {
        guard isEnabled(), event.momentumPhase.isEmpty else {
            return
        }
        if event.phase.contains(.began) {
            accumulator.beginGesture()
        }
        let fingerDirection: CGFloat = event.isDirectionInvertedFromDevice ? 1 : -1
        let swipe = accumulator.consume(
            fingerDeltaX: event.scrollingDeltaX * fingerDirection,
            deltaY: event.scrollingDeltaY
        )
        if let swipe {
            onSwipe(swipe)
        }
    }
}
