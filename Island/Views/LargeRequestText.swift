import AppKit
import ClaudeCode
import IslandUI
import SwiftUI

/// The text of a huge request, which SwiftUI would freeze on: TextKit lays out only what is
/// scrolled to. It looks like the text of an ordinary one.
struct LargeRequestText: NSViewRepresentable {
    let details: [PermissionDetail]
    let onEndVisibility: (Bool) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeNSView(context: Context) -> NSScrollView {
        let textView = NSTextView(usingTextLayoutManager: false)
        textView.isEditable = false
        textView.isSelectable = false
        textView.drawsBackground = false
        textView.textContainerInset = NSSize(width: 7, height: RestingScrollView.topMargin)
        textView.autoresizingMask = [.width]
        textView.isVerticallyResizable = true
        textView.maxSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: .greatestFiniteMagnitude)
        textView.textContainer?.widthTracksTextView = true
        textView.layoutManager?.allowsNonContiguousLayout = true
        textView.textStorage?.setAttributedString(Self.text(details))

        let scrollView = RestingScrollView()
        scrollView.drawsBackground = false
        scrollView.hasVerticalScroller = true
        scrollView.scrollerStyle = .overlay
        scrollView.documentView = textView
        scrollView.contentView.postsBoundsChangedNotifications = true
        context.coordinator.observe(scrollView, onEndVisibility: onEndVisibility)
        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {}

    private static func text(_ details: [PermissionDetail]) -> NSAttributedString {
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineSpacing = 3
        let value: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedSystemFont(ofSize: 12, weight: .medium),
            .foregroundColor: NSColor(IslandTheme.primary),
            .paragraphStyle: paragraph,
        ]
        let label: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 12, weight: .semibold),
            .foregroundColor: NSColor(IslandTheme.secondary),
            .paragraphStyle: paragraph,
        ]
        let text = NSMutableAttributedString()
        for (index, detail) in details.enumerated() {
            if index > 0 {
                text.append(NSAttributedString(string: "\n", attributes: value))
            }
            if let heading = detail.label {
                let separator = detail.isHeading ? "" : detail.startsOwnLine ? ":\n" : ": "
                text.append(NSAttributedString(string: heading + separator, attributes: label))
            }
            text.append(NSAttributedString(string: detail.value, attributes: value))
        }
        return text
    }

    @MainActor
    final class Coordinator: NSObject {
        private var onEndVisibility: ((Bool) -> Void)?
        private var isEndVisible = false

        func observe(_ scrollView: NSScrollView, onEndVisibility: @escaping (Bool) -> Void) {
            self.onEndVisibility = onEndVisibility
            NotificationCenter.default.addObserver(
                self,
                selector: #selector(didScroll),
                name: NSView.boundsDidChangeNotification,
                object: scrollView.contentView
            )
        }

        @objc private func didScroll(_ notification: Notification) {
            guard
                let clipView = notification.object as? NSClipView,
                let textView = clipView.documentView as? NSTextView,
                let layoutManager = textView.layoutManager,
                let container = textView.textContainer,
                layoutManager.numberOfGlyphs > 0
            else {
                return
            }
            // Asked of the glyphs: the height of a text laid out in pieces is only an estimate.
            let visible = clipView.bounds.offsetBy(dx: -textView.textContainerOrigin.x, dy: -textView.textContainerOrigin.y)
            let glyphs = layoutManager.glyphRange(forBoundingRect: visible, in: container)
            var isVisible = NSMaxRange(glyphs) >= layoutManager.numberOfGlyphs
            if isVisible {
                let last = NSRange(location: layoutManager.numberOfGlyphs - 1, length: 1)
                isVisible = layoutManager.boundingRect(forGlyphRange: last, in: container).maxY <= visible.maxY + 2
            }
            if isVisible != isEndVisible {
                isEndVisible = isVisible
                onEndVisibility?(isVisible)
            }
        }
    }
}

/// Opens on the margin above the text. During its first layouts, a text view may bring its first
/// glyph to the top edge, past that margin: this undoes it, until the text really scrolls.
private final class RestingScrollView: NSScrollView {
    static let topMargin: CGFloat = 10
    private var isAtRest = true

    override func reflectScrolledClipView(_ clipView: NSClipView) {
        if isAtRest, clipView.bounds.origin.y != 0 {
            if clipView.bounds.origin.y == Self.topMargin {
                clipView.setBoundsOrigin(.zero)
            } else {
                isAtRest = false
            }
        }
        super.reflectScrolledClipView(clipView)
    }
}
