public struct BatteryStatus: Sendable, Equatable {
    public let level: Double
    public let isPluggedIn: Bool
    public let isCharging: Bool
    public let isCharged: Bool

    public init(level: Double, isPluggedIn: Bool, isCharging: Bool, isCharged: Bool) {
        self.level = min(max(level, 0), 1)
        self.isPluggedIn = isPluggedIn
        self.isCharging = isCharging
        self.isCharged = isCharged
    }

    init?(description: [String: Any]) {
        guard description["Type"] as? String == "InternalBattery",
              description["Is Present"] as? Bool ?? true,
              let current = description["Current Capacity"] as? Int,
              let maximum = description["Max Capacity"] as? Int, maximum > 0 else {
            return nil
        }
        self.init(
            level: Double(current) / Double(maximum),
            isPluggedIn: description["Power Source State"] as? String == "AC Power",
            isCharging: description["Is Charging"] as? Bool ?? false,
            isCharged: description["Is Charged"] as? Bool ?? false
        )
    }

    public var percentage: Int {
        Int((level * 100).rounded())
    }
}
