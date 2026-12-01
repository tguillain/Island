import AppKit
import SwiftUI

struct StackDragSource: NSViewRepresentable {
    let urls: [URL]
    let onClick: () -> Void

    func makeNSView(context: Context) -> StackDragSourceView {
        StackDragSourceView()
    }

    func updateNSView(_ view: StackDragSourceView, context: Context) {
        view.urls = urls
        view.onClick = onClick
    }
}

final class StackDragSourceView: NSView, NSDraggingSource {
    private static let previewSize: CGFloat = 44
    private static let previewOffset: CGFloat = 6

    var urls: [URL] = []
    var onClick: (() -> Void)?
    private var pressEvent: NSEvent?

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool {
        true
    }

    override func mouseDown(with event: NSEvent) {
        pressEvent = event
    }

    override func mouseDragged(with event: NSEvent) {
        guard let pressEvent, !urls.isEmpty else {
            return
        }
        self.pressEvent = nil
        let origin = convert(pressEvent.locationInWindow, from: nil)
        let items = urls.enumerated().map { index, url in
            let item = NSDraggingItem(pasteboardWriter: url as NSURL)
            let offset = CGFloat(min(index, 3)) * Self.previewOffset
            let frame = CGRect(
                x: origin.x - Self.previewSize / 2 + offset,
                y: origin.y - Self.previewSize / 2 - offset,
                width: Self.previewSize,
                height: Self.previewSize
            )
            item.setDraggingFrame(frame, contents: NSWorkspace.shared.icon(forFile: url.path))
            return item
        }
        beginDraggingSession(with: items, event: pressEvent, source: self)
    }

    override func mouseUp(with event: NSEvent) {
        if pressEvent != nil {
            onClick?()
        }
        pressEvent = nil
    }

    func draggingSession(_ session: NSDraggingSession, sourceOperationMaskFor context: NSDraggingContext) -> NSDragOperation {
        context == .outsideApplication ? [.copy, .generic] : []
    }
}
