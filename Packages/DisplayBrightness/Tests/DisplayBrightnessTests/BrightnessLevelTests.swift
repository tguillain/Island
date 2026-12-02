import Testing
@testable import DisplayBrightness

struct BrightnessLevelTests {
    @Test(arguments: [(-0.3, 0.0), (0.4, 0.4), (1.7, 1.0)])
    func clampsToDisplayRange(level: Double, expected: Double) {
        #expect(BrightnessLevel.clamped(level) == expected)
    }
}
