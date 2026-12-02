import CoreGraphics

public enum ArtworkMetrics {
    static let size: CGFloat = 56
    static let enlargedSize: CGFloat = 150

    public static var enlargedExtraHeight: CGFloat {
        enlargedSize - size
    }
}
