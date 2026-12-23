import AppKit

@MainActor
public final class PointerTracker {
    private let state: @MainActor (CGPoint) -> PointerState
    private let onChange: @MainActor (PointerState) -> Void
    private let onPress: @MainActor (CGPoint) -> Void
    private var monitors: [Any] = []
    private var current = PointerState.outside

    public init(
        state: @escaping @MainActor (CGPoint) -> PointerState,
        onChange: @escaping @MainActor (PointerState) -> Void,
        onPress: @escaping @MainActor (CGPoint) -> Void
    ) {
        self.state = state
        self.onChange = onChange
        self.onPress = onPress
    }

    public func start() {
        monitor([.mouseMoved, .leftMouseDragged]) { [weak self] in
            self?.update()
        }
        // Watching clicks, unlike keys, asks for no permission.
        monitor([.leftMouseDown, .rightMouseDown, .otherMouseDown]) { [weak self] in
            self?.press()
        }
    }

    public func stop() {
        monitors.forEach(NSEvent.removeMonitor)
        monitors.removeAll()
    }

    /// Events for other apps and for our own windows.
    private func monitor(_ events: NSEvent.EventTypeMask, _ action: @escaping @MainActor () -> Void) {
        if let global = NSEvent.addGlobalMonitorForEvents(matching: events, handler: { _ in
            MainActor.assumeIsolated { action() }
        }) {
            monitors.append(global)
        }
        if let local = NSEvent.addLocalMonitorForEvents(matching: events, handler: { event in
            MainActor.assumeIsolated { action() }
            return event
        }) {
            monitors.append(local)
        }
    }

    private func press() {
        onPress(NSEvent.mouseLocation)
        // The press may have closed the island: the window must not take the next one.
        update()
    }

    private func update() {
        let next = state(NSEvent.mouseLocation)
        guard next != current else {
            return
        }
        current = next
        onChange(next)
    }
}
