import Carbon.HIToolbox

public struct HotKey: Sendable, Hashable {
    public struct Modifiers: OptionSet, Sendable, Hashable {
        public let rawValue: Int

        public init(rawValue: Int) {
            self.rawValue = rawValue
        }

        public static let control = Modifiers(rawValue: 1 << 0)
        public static let option = Modifiers(rawValue: 1 << 1)
        public static let shift = Modifiers(rawValue: 1 << 2)
        public static let command = Modifiers(rawValue: 1 << 3)

        var carbonFlags: UInt32 {
            var flags = 0
            if contains(.control) { flags |= controlKey }
            if contains(.option) { flags |= optionKey }
            if contains(.shift) { flags |= shiftKey }
            if contains(.command) { flags |= cmdKey }
            return UInt32(flags)
        }

        var symbols: String {
            [(Modifiers.control, "⌃"), (.option, "⌥"), (.shift, "⇧"), (.command, "⌘")]
                .filter { contains($0.0) }
                .map(\.1)
                .joined()
        }
    }

    public let keyCode: UInt32
    public let modifiers: Modifiers
    let keyLabel: String

    public init(keyCode: Int, modifiers: Modifiers, keyLabel: String) {
        self.keyCode = UInt32(keyCode)
        self.modifiers = modifiers
        self.keyLabel = keyLabel
    }

    public var displayName: String {
        modifiers.symbols + keyLabel
    }

    public static let leftArrow = HotKey(keyCode: kVK_LeftArrow, modifiers: [], keyLabel: "←")
    public static let rightArrow = HotKey(keyCode: kVK_RightArrow, modifiers: [], keyLabel: "→")
    public static let returnKey = HotKey(keyCode: kVK_Return, modifiers: [], keyLabel: "↩")
    public static let escape = HotKey(keyCode: kVK_Escape, modifiers: [], keyLabel: "⎋")
}
