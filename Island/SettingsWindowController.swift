import AppKit
import SwiftUI

struct SettingsTab {
    let title: String
    let symbolName: String
    let content: AnyView

    init<Content: View>(title: String, symbolName: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.symbolName = symbolName
        self.content = AnyView(content())
    }
}

@MainActor
final class SettingsWindowController {
    private let window: NSWindow
    private let tabViewController = SettingsTabViewController()

    init(tabs: [SettingsTab]) {
        tabViewController.tabStyle = .toolbar
        for tab in tabs {
            let hostingController = NSHostingController(rootView: AnyView(ScrollView { tab.content }))
            hostingController.sizingOptions = []
            hostingController.title = tab.title
            tabViewController.contents.append(tab.content)
            let item = NSTabViewItem(viewController: hostingController)
            item.label = tab.title
            item.image = NSImage(systemSymbolName: tab.symbolName, accessibilityDescription: tab.title)
            tabViewController.addTabViewItem(item)
        }
        window = NSWindow(contentViewController: tabViewController)
        window.styleMask = [.titled, .closable]
        window.toolbarStyle = .preference
        window.isReleasedWhenClosed = false
    }

    #if DEBUG
    /// The window number of a tab, shown for a sample rendering.
    func showSample(tab index: Int) -> Int {
        show()
        tabViewController.selectedTabViewItemIndex = index
        tabViewController.fitWindowToSelectedTab()
        return window.windowNumber
    }
    #endif

    func show() {
        if !window.isVisible {
            tabViewController.fitWindowToSelectedTab()
            window.center()
        }
        NSApplication.shared.activate()
        window.makeKeyAndOrderFront(nil)
    }
}

private final class SettingsTabViewController: NSTabViewController {
    private static let screenMargin: CGFloat = 40

    var contents: [AnyView] = []

    override func tabView(_ tabView: NSTabView, didSelect tabViewItem: NSTabViewItem?) {
        super.tabView(tabView, didSelect: tabViewItem)
        fitWindowToSelectedTab()
    }

    func fitWindowToSelectedTab() {
        guard contents.indices.contains(selectedTabViewItemIndex), let window = view.window else {
            return
        }
        let naturalSize = NSHostingView(rootView: contents[selectedTabViewItemIndex]).fittingSize
        let naturalFrame = window.frameRect(forContentRect: CGRect(origin: .zero, size: naturalSize))
        let visibleFrame = (window.screen ?? NSScreen.main)?.visibleFrame ?? naturalFrame
        let height = min(naturalFrame.height, visibleFrame.height - 2 * Self.screenMargin)
        let top = min(window.isVisible ? window.frame.maxY : visibleFrame.maxY, visibleFrame.maxY - Self.screenMargin)
        let frame = CGRect(x: window.frame.minX, y: max(top - height, visibleFrame.minY), width: naturalFrame.width, height: height)
        window.setFrame(frame, display: true, animate: window.isVisible)
    }
}
