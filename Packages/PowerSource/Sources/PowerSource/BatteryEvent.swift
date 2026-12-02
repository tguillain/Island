public enum BatteryEvent: Sendable, Equatable {
    case pluggedIn(BatteryStatus)
    case low(BatteryStatus)

    static let lowThresholds = [0.2, 0.1]

    public init?(from previous: BatteryStatus, to current: BatteryStatus) {
        if current.isPluggedIn {
            guard !previous.isPluggedIn else {
                return nil
            }
            self = .pluggedIn(current)
            return
        }
        let crossedThreshold = Self.lowThresholds.contains { previous.level >= $0 && current.level < $0 }
        guard crossedThreshold || previous.isPluggedIn && current.level < Self.lowThresholds[0] else {
            return nil
        }
        self = .low(current)
    }

    public var isLow: Bool {
        if case .low = self {
            return true
        }
        return false
    }

    public var status: BatteryStatus {
        switch self {
        case .pluggedIn(let status), .low(let status):
            status
        }
    }
}
