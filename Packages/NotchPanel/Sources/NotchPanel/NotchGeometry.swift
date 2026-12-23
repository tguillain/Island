import AppKit

public struct NotchGeometry: Equatable, Sendable {
    public static let fallbackNotchSize = CGSize(width: 185, height: 24)

    public let screenFrame: CGRect
    public let notchSize: CGSize
    /// False on a screen without a camera housing, where the island draws a notch of its own.
    public let hasNotch: Bool

    public init(screenFrame: CGRect, notchSize: CGSize, hasNotch: Bool = true) {
        self.screenFrame = screenFrame
        self.notchSize = notchSize
        self.hasNotch = hasNotch
    }

    @MainActor
    public init(screen: NSScreen) {
        guard
            screen.safeAreaInsets.top > 0,
            let leftArea = screen.auxiliaryTopLeftArea,
            let rightArea = screen.auxiliaryTopRightArea
        else {
            let menuBarHeight = screen.frame.maxY - screen.visibleFrame.maxY
            let height = max(menuBarHeight, Self.fallbackNotchSize.height)
            self.init(screenFrame: screen.frame, notchSize: CGSize(width: Self.fallbackNotchSize.width, height: height), hasNotch: false)
            return
        }
        let width = screen.frame.width - leftArea.width - rightArea.width
        self.init(screenFrame: screen.frame, notchSize: CGSize(width: width, height: screen.safeAreaInsets.top))
    }

    public func topCenteredRect(size: CGSize) -> CGRect {
        CGRect(
            x: screenFrame.midX - size.width / 2,
            y: screenFrame.maxY - size.height,
            width: size.width,
            height: size.height
        )
    }
}
