import AppKit

@MainActor
public final class FileDragMonitor {
    private static let pollInterval: Duration = .milliseconds(100)

    private let pasteboard = NSPasteboard(name: .drag)
    private let onBegin: @MainActor () -> Void
    private let onEnd: @MainActor () -> Void
    private var monitor: Any?
    private var pollTask: Task<Void, Never>?
    private var tracker = FileDragTracker()

    public init(onBegin: @escaping @MainActor () -> Void, onEnd: @escaping @MainActor () -> Void) {
        self.onBegin = onBegin
        self.onEnd = onEnd
    }

    public func start() {
        tracker.mouseWentDown(changeCount: pasteboard.changeCount)
        monitor = NSEvent.addGlobalMonitorForEvents(matching: .leftMouseDown) { [weak self] _ in
            MainActor.assumeIsolated { self?.watchCurrentPress() }
        }
    }

    public func stop() {
        if let monitor {
            NSEvent.removeMonitor(monitor)
        }
        monitor = nil
        pollTask?.cancel()
        finish()
    }

    private func watchCurrentPress() {
        tracker.mouseWentDown(changeCount: pasteboard.changeCount)
        pollTask?.cancel()
        pollTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: Self.pollInterval)
                guard let self, self.poll() else {
                    return
                }
            }
        }
    }

    private func poll() -> Bool {
        let isPressed = NSEvent.pressedMouseButtons & 1 == 1
        let hasFiles = pasteboard.canReadObject(forClasses: [NSURL.self], options: [.urlReadingFileURLsOnly: true])
        switch tracker.update(isPressed: isPressed, changeCount: pasteboard.changeCount, hasFiles: hasFiles) {
        case .began:
            onBegin()
        case .ended:
            onEnd()
        case .none:
            break
        }
        return isPressed
    }

    private func finish() {
        if tracker.reset() {
            onEnd()
        }
    }
}

struct FileDragTracker: Equatable {
    enum Transition: Equatable {
        case began
        case ended
    }

    private var changeCountAtPress = 0
    private(set) var isDragging = false

    mutating func mouseWentDown(changeCount: Int) {
        changeCountAtPress = changeCount
    }

    mutating func update(isPressed: Bool, changeCount: Int, hasFiles: Bool) -> Transition? {
        if !isPressed {
            return reset() ? .ended : nil
        }
        guard !isDragging, changeCount != changeCountAtPress, hasFiles else {
            return nil
        }
        isDragging = true
        return .began
    }

    mutating func reset() -> Bool {
        defer { isDragging = false }
        return isDragging
    }
}
