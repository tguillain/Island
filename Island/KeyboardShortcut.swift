import Carbon.HIToolbox
import HotKeys

enum KeyboardShortcut: String, CaseIterable, Identifiable {
    case controlOptionI
    case controlCommandI
    case optionCommandI
    case off

    var id: String {
        rawValue
    }

    var hotKey: HotKey? {
        switch self {
        case .controlOptionI:
            HotKey(keyCode: kVK_ANSI_I, modifiers: [.control, .option], keyLabel: "I")
        case .controlCommandI:
            HotKey(keyCode: kVK_ANSI_I, modifiers: [.control, .command], keyLabel: "I")
        case .optionCommandI:
            HotKey(keyCode: kVK_ANSI_I, modifiers: [.option, .command], keyLabel: "I")
        case .off:
            nil
        }
    }

    var label: String {
        hotKey?.displayName ?? "Off"
    }
}
