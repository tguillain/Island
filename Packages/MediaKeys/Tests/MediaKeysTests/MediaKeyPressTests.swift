import Testing
@testable import MediaKeys

struct MediaKeyPressTests {
    @Test(arguments: [
        (0x0000_0A00, MediaKey.volumeUp, true),
        (0x0001_0B00, .volumeDown, false),
        (0x0007_0A00, .mute, true),
        (0x0002_0A01, .brightnessUp, true),
        (0x0003_0B00, .brightnessDown, false),
    ])
    func parsesAuxiliaryKeyData(data1: Int, key: MediaKey, isKeyDown: Bool) {
        #expect(MediaKeyPress(data1: data1, isFineStep: false) == MediaKeyPress(key: key, isKeyDown: isKeyDown, isFineStep: false))
    }

    @Test func ignoresOtherKeysAndStates() {
        #expect(MediaKeyPress(data1: 0x0010_0A00, isFineStep: false) == nil)
        #expect(MediaKeyPress(data1: 0x0000_0C00, isFineStep: false) == nil)
    }

    @Test func stepsBySixteenths() {
        let up = MediaKeyPress(key: .volumeUp, isKeyDown: true, isFineStep: false)
        let down = MediaKeyPress(key: .brightnessDown, isKeyDown: true, isFineStep: false)

        #expect(up.adjusted(0.5) == 0.5625)
        #expect(up.adjusted(0.59) == 0.625)
        #expect(down.adjusted(0.5) == 0.4375)
    }

    @Test func stepsFinelyWithOptionShift() {
        #expect(MediaKeyPress(key: .volumeUp, isKeyDown: true, isFineStep: true).adjusted(0.5) == 0.515625)
    }

    @Test func staysWithinBounds() {
        #expect(MediaKeyPress(key: .volumeUp, isKeyDown: true, isFineStep: false).adjusted(1) == 1)
        #expect(MediaKeyPress(key: .volumeDown, isKeyDown: true, isFineStep: false).adjusted(0) == 0)
        #expect(MediaKeyPress(key: .mute, isKeyDown: true, isFineStep: false).adjusted(0.25) == 0.25)
    }
}
