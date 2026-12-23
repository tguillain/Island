import CoreGraphics

/// The island's widths, all built around the notch of the actual screen: content sits on each
/// side of the camera and never under it.
public struct IslandLayout: Equatable, Sendable {
    /// Width of the open island around a 185 pt notch.
    public static let standardExpandedWidth: CGFloat = 464
    /// Room the five page icons need on the left of the camera.
    public static let minimumExpandedSide: CGFloat = 139.5
    public static let compactSide: CGFloat = 34.5
    /// Side of the volume, brightness and battery levels.
    public static let meterSide: CGFloat = 103.5
    public static let detachedDiameter: CGFloat = 26
    public static let detachedGap: CGFloat = 8

    public let notchWidth: CGFloat

    public init(notchWidth: CGFloat) {
        self.notchWidth = notchWidth
    }

    public var expandedWidth: CGFloat {
        max(Self.standardExpandedWidth, notchWidth + 2 * Self.minimumExpandedSide)
    }

    public var compactWidth: CGFloat {
        notchWidth + 2 * Self.compactSide
    }

    public var meterWidth: CGFloat {
        notchWidth + 2 * Self.meterSide
    }

    /// From the centre of the compact island to the centre of a detached activity.
    public var detachedOffset: CGFloat {
        compactWidth / 2 + Self.detachedGap + Self.detachedDiameter / 2
    }

    /// Where a detached activity sits beside the compact island, in screen coordinates.
    public func detachedFrame(onLeadingSide: Bool, beside island: CGRect) -> CGRect {
        let diameter = Self.detachedDiameter
        let centre = island.midX + (onLeadingSide ? -detachedOffset : detachedOffset)
        let top = island.maxY - max(0, (island.height - diameter) / 2)
        return CGRect(x: centre - diameter / 2, y: top - diameter, width: diameter, height: diameter)
    }

    public func side(of width: CGFloat) -> CGFloat {
        (width - notchWidth) / 2
    }
}
