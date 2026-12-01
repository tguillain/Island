import Foundation

public enum ShelfRetention: String, CaseIterable, Identifiable, Sendable {
    case hour
    case day
    case week
    case forever

    public var id: String {
        rawValue
    }

    public var interval: TimeInterval? {
        switch self {
        case .hour:
            3_600
        case .day:
            86_400
        case .week:
            604_800
        case .forever:
            nil
        }
    }

    public var label: String {
        switch self {
        case .hour:
            "After 1 hour"
        case .day:
            "After 1 day"
        case .week:
            "After 1 week"
        case .forever:
            "Never"
        }
    }
}
