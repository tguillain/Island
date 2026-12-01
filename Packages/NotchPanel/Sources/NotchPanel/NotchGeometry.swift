import AppKit

public struct NotchGeometry: Equatable, Sendable {
    public static let fallbackNotchSize = CGSize(width: 200, height: 32)

    public let screenFrame: CGRect
    public let notchSize: CGSize

    public init(screenFrame: CGRect, notchSize: CGSize) {
        self.screenFrame = screenFrame
        self.notchSize = notchSize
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
            self.init(screenFrame: screen.frame, notchSize: CGSize(width: Self.fallbackNotchSize.width, height: height))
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
