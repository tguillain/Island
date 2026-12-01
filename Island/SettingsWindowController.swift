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
            let hostingController = NSHostingController(rootView: tab.content)
            hostingController.sizingOptions = [.preferredContentSize]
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
    override func tabView(_ tabView: NSTabView, didSelect tabViewItem: NSTabViewItem?) {
        super.tabView(tabView, didSelect: tabViewItem)
        fitWindowToSelectedTab()
    }

    func fitWindowToSelectedTab() {
        let selectedItem = tabViewItems.indices.contains(selectedTabViewItemIndex) ? tabViewItems[selectedTabViewItemIndex] : nil
        guard let contentView = selectedItem?.viewController?.view, let window = view.window else {
            return
        }
        let contentSize = contentView.fittingSize
        let frame = window.frameRect(forContentRect: CGRect(origin: .zero, size: contentSize))
        let origin = CGPoint(x: window.frame.minX, y: window.frame.maxY - frame.height)
        window.setFrame(CGRect(origin: origin, size: frame.size), display: true, animate: window.isVisible)
    }
}
