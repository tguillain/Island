public struct ScreenDescriptor: Identifiable, Sendable, Equatable {
    public let id: String
    public let name: String
    public let hasNotch: Bool

    public init(id: String, name: String, hasNotch: Bool) {
        self.id = id
        self.name = name
        self.hasNotch = hasNotch
    }
}

public enum ScreenSelection: Sendable, Hashable {
    case automatic
    case primary
    case display(id: String)

    private static let automaticValue = "automatic"
    private static let primaryValue = "primary"

    public init(storedValue: String) {
        switch storedValue {
        case Self.primaryValue:
            self = .primary
        case Self.automaticValue, "":
            self = .automatic
        default:
            self = .display(id: storedValue)
        }
    }

    public var storedValue: String {
        switch self {
        case .automatic:
            Self.automaticValue
        case .primary:
            Self.primaryValue
        case .display(let id):
            id
        }
    }

    public func resolve(in screens: [ScreenDescriptor]) -> ScreenDescriptor? {
        switch self {
        case .automatic:
            screens.first(where: \.hasNotch) ?? screens.first
        case .primary:
            screens.first
        case .display(let id):
            screens.first { $0.id == id } ?? ScreenSelection.automatic.resolve(in: screens)
        }
    }
}
