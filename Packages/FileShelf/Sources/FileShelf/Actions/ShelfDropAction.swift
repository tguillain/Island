public enum ShelfDropAction: String, CaseIterable, Identifiable, Sendable {
    case keep
    case airDrop
    case zip

    public var id: String {
        rawValue
    }

    public var title: String {
        switch self {
        case .keep:
            "Keep on shelf"
        case .airDrop:
            "AirDrop"
        case .zip:
            "Zip and keep"
        }
    }

    public var symbolName: String {
        switch self {
        case .keep:
            "tray.and.arrow.down"
        case .airDrop:
            "dot.radiowaves.left.and.right"
        case .zip:
            "doc.zipper"
        }
    }
}
