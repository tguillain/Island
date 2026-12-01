public struct AirPlayDevice: Identifiable, Sendable, Equatable {
    public enum Kind: Sendable, Equatable {
        case computer
        case homePod
        case appleTV
        case television
        case speaker

        init(scriptValue: String) {
            let value = scriptValue.lowercased()
            if value.contains("computer") {
                self = .computer
            } else if value.contains("homepod") {
                self = .homePod
            } else if value.contains("apple tv") {
                self = .appleTV
            } else if value == "tv" || value.contains("television") {
                self = .television
            } else {
                self = .speaker
            }
        }
    }

    public let id: String
    public let name: String
    public let kind: Kind
    public let isAvailable: Bool
    public let isSelected: Bool

    public var isComputer: Bool {
        kind == .computer
    }

    public var symbolName: String {
        switch kind {
        case .computer:
            "laptopcomputer"
        case .homePod:
            "homepod"
        case .appleTV:
            "appletv"
        case .television:
            "tv"
        case .speaker:
            "hifispeaker"
        }
    }

    init?(values: [String?]) {
        guard values.count >= 5, let id = values[0], !id.isEmpty, let name = values[1] else {
            return nil
        }
        self.id = id
        self.name = name
        self.kind = Kind(scriptValue: values[2] ?? "")
        self.isAvailable = values[3]?.lowercased() == "true"
        self.isSelected = values[4]?.lowercased() == "true"
    }

    init(id: String, name: String, kind: Kind, isAvailable: Bool, isSelected: Bool) {
        self.id = id
        self.name = name
        self.kind = kind
        self.isAvailable = isAvailable
        self.isSelected = isSelected
    }

    static func selection(afterToggling device: AirPlayDevice, in devices: [AirPlayDevice]) -> [String] {
        let remote = devices.filter { !$0.isComputer && $0.isSelected }.map(\.id)
        let toggled = remote.contains(device.id) ? remote.filter { $0 != device.id } : remote + [device.id]
        guard !toggled.isEmpty else {
            return devices.filter(\.isComputer).map(\.id)
        }
        let keepsComputer = devices.contains { $0.isComputer && $0.isSelected }
        return (keepsComputer ? devices.filter(\.isComputer).map(\.id) : []) + toggled
    }
}
