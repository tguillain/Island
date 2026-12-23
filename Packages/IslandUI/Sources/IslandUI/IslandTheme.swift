import SwiftUI

/// Colours, sizes and radii shared by every part of the island. Only one value at a time is
/// coloured, on the right of the camera: orange when something waits for the user, red for a
/// failure or a low battery, green for the battery, the artwork's colour for music.
public enum IslandTheme {
    public static let primary = Color.white
    /// The body of an alert.
    public static let body = Color.white.opacity(0.82)
    /// The second line of a highlighted row.
    public static let highlightedSecondary = Color.white.opacity(0.78)
    /// Quiet text buttons, such as Clear.
    public static let quiet = Color.white.opacity(0.72)
    public static let secondary = Color.white.opacity(0.62)

    public static let fill = Color.white.opacity(0.18)
    public static let rowHighlight = Color.white.opacity(0.12)
    public static let progressTrack = Color.white.opacity(0.24)
    public static let meterTrack = Color.white.opacity(0.28)
    public static let surface = Color(red: 28 / 255, green: 28 / 255, blue: 30 / 255)

    public static let attention = Color(red: 1, green: 146 / 255, blue: 48 / 255)
    public static let failure = Color(red: 1, green: 66 / 255, blue: 69 / 255)
    public static let success = Color(red: 48 / 255, green: 209 / 255, blue: 88 / 255)

    /// Side and bottom margin of the content under the camera.
    public static let contentInset: CGFloat = 16
    /// Space between the camera band and the content.
    public static let contentGap: CGFloat = 8
    public static let rowHeight: CGFloat = 44
    public static let rowInset: CGFloat = 8
    /// The bottom corners of the open island. Whatever sits in them is rounded around the same
    /// centre, so that the black border keeps one thickness.
    public static let islandRadius: CGFloat = 26
    public static let rowRadius = islandRadius - rowInset
    public static let panelRadius = islandRadius - contentInset
    /// Rows shown before a list scrolls.
    public static let visibleRows = 3
    public static let buttonWidth: CGFloat = 116
    public static let buttonHeight: CGFloat = 28
}
