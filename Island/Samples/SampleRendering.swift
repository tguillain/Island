#if DEBUG
import AppKit
import SwiftUI

/// Draws the island and the settings window from sample data into PNG files, then quits.
/// `--readme-screenshots <folder>` writes the README images, `--design-screenshots <folder>`
/// every screen and state of the design boards.
struct SampleRendering {
    private enum Set: String, CaseIterable {
        case readme = "--readme-screenshots"
        case design = "--design-screenshots"
    }

    private let set: Set
    private let directory: URL

    init?(arguments: [String]) {
        for set in Set.allCases {
            if let index = arguments.firstIndex(of: set.rawValue), arguments.indices.contains(index + 1) {
                self.set = set
                directory = URL(fileURLWithPath: arguments[index + 1], isDirectory: true)
                return
            }
        }
        return nil
    }

    @MainActor
    func run() {
        let application = NSApplication.shared
        application.setActivationPolicy(.accessory)
        Task {
            try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            switch set {
            case .readme:
                await ReadmeScreenshots.render(to: directory)
            case .design:
                await DesignScreenshots.render(to: directory)
            }
            SampleData.cleanUp()
            exit(0)
        }
        application.run()
    }
}

extension EnvironmentValues {
    /// Set while a view is drawn into a PNG.
    @Entry var isSampleRendering = false
}

@MainActor
enum SampleRenderer {
    private static let settleDelay: Duration = .milliseconds(900)

    /// Lays the view out in a window off screen, then draws it at the given scale.
    static func write(_ view: some View, size: CGSize, scale: CGFloat, to url: URL, after delay: Duration? = nil) async {
        let hostingView = NSHostingView(rootView: view.frame(width: size.width, height: size.height).environment(\.isSampleRendering, true))
        hostingView.frame = CGRect(origin: .zero, size: size)
        let window = NSWindow(
            contentRect: CGRect(origin: CGPoint(x: -10_000, y: -10_000), size: size),
            styleMask: .borderless,
            backing: .buffered,
            defer: false
        )
        window.isReleasedWhenClosed = false
        window.contentView = hostingView
        window.orderFrontRegardless()
        try? await Task.sleep(for: delay ?? settleDelay)
        defer { window.close() }
        guard let bitmap = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: Int(size.width * scale),
            pixelsHigh: Int(size.height * scale),
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        ) else {
            return
        }
        bitmap.size = size
        hostingView.cacheDisplay(in: hostingView.bounds, to: bitmap)
        try? bitmap.representation(using: .png, properties: [:])?.write(to: url)
    }
}
#endif
