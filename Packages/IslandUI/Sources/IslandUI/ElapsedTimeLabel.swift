import Foundation

public enum ElapsedTimeLabel {
    public static func text(since start: Date, now: Date) -> String {
        let seconds = max(0, Int(now.timeIntervalSince(start)))
        switch seconds {
        case ..<60:
            return "now"
        case ..<3_600:
            return "\(seconds / 60) min"
        case ..<86_400:
            return "\(seconds / 3_600) h"
        default:
            return "\(seconds / 86_400) d"
        }
    }
}
