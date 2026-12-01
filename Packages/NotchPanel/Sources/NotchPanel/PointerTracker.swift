import AppKit

@MainActor
public final class PointerTracker {
    private let hitRect: @MainActor () -> CGRect
    private let onChange: @MainActor (Bool) -> Void
    private var monitors: [Any] = []
    private var isInside = false

    public init(hitRect: @escaping @MainActor () -> CGRect, onChange: @escaping @MainActor (Bool) -> Void) {
        self.hitRect = hitRect
        self.onChange = onChange
    }

    public func start() {
        let events: NSEvent.EventTypeMask = [.mouseMoved, .leftMouseDragged]
        if let global = NSEvent.addGlobalMonitorForEvents(matching: events, handler: { [weak self] _ in
            MainActor.assumeIsolated { self?.update() }
        }) {
            monitors.append(global)
        }
        if let local = NSEvent.addLocalMonitorForEvents(matching: events, handler: { [weak self] event in
            MainActor.assumeIsolated { self?.update() }
            return event
        }) {
            monitors.append(local)
        }
    }

    public func stop() {
        monitors.forEach(NSEvent.removeMonitor)
        monitors.removeAll()
    }

    private func update() {
        let inside = hitRect().insetBy(dx: 0, dy: -1).contains(NSEvent.mouseLocation)
        guard inside != isInside else {
            return
        }
        isInside = inside
        onChange(inside)
    }
}
