import Foundation

public struct AccessoryBattery: Sendable, Equatable {
    public let name: String
    public let left: Int?
    public let right: Int?
    public let chargingCase: Int?
    public let main: Int?

    public init(name: String, left: Int?, right: Int?, chargingCase: Int?, main: Int?) {
        self.name = name
        self.left = left
        self.right = right
        self.chargingCase = chargingCase
        self.main = main
    }

    public var headphones: Int? {
        let buds = [left, right].compactMap { $0 }
        return buds.min() ?? main
    }

    public var hasLevels: Bool {
        headphones != nil || chargingCase != nil
    }
}

enum SystemProfilerBattery {
    private static let connectedKey = "device_connected"

    static func batteries(fromJSON data: Data) -> [AccessoryBattery] {
        guard
            let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let controllers = root["SPBluetoothDataType"] as? [[String: Any]]
        else {
            return []
        }
        return controllers
            .compactMap { $0[connectedKey] as? [[String: Any]] }
            .flatMap { $0 }
            .flatMap { entry in
                entry.compactMap { name, value in
                    (value as? [String: Any]).map { battery(named: name, from: $0) }
                }
            }
            .filter(\.hasLevels)
    }

    static func percentage(from value: Any?) -> Int? {
        guard let text = value as? String else {
            return nil
        }
        let digits = text.filter(\.isNumber)
        return digits.isEmpty ? nil : Int(digits)
    }

    private static func battery(named name: String, from info: [String: Any]) -> AccessoryBattery {
        AccessoryBattery(
            name: name,
            left: percentage(from: info["device_batteryLevelLeft"]),
            right: percentage(from: info["device_batteryLevelRight"]),
            chargingCase: percentage(from: info["device_batteryLevelCase"]),
            main: percentage(from: info["device_batteryLevelMain"])
        )
    }
}
