import Carbon.HIToolbox
import Testing
@testable import HotKeys

struct HotKeyTests {
    @Test func showsModifiersInMenuOrder() {
        let hotKey = HotKey(keyCode: kVK_ANSI_I, modifiers: [.command, .option, .control], keyLabel: "I")

        #expect(hotKey.displayName == "⌃⌥⌘I")
    }

    @Test func mapsModifiersToCarbonFlags() {
        let flags = HotKey.Modifiers([.control, .option]).carbonFlags

        #expect(flags == UInt32(controlKey | optionKey))
        #expect(HotKey.Modifiers().carbonFlags == 0)
    }

    @Test func namesNavigationKeys() {
        #expect([HotKey.leftArrow, .rightArrow, .returnKey, .escape].map(\.displayName) == ["←", "→", "↩", "⎋"])
    }
}
