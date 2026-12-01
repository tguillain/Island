import Testing
@testable import AppleMusic

struct ArtworkAccentTests {
    private static let darkGray = RGBColor(red: 0.1, green: 0.1, blue: 0.1)
    private static let white = RGBColor(red: 1, green: 1, blue: 1)
    private static let vividBlue = RGBColor(red: 0.1, green: 0.3, blue: 0.9)
    private static let dullRed = RGBColor(red: 0.5, green: 0.35, blue: 0.35)

    @Test func picksDominantVividHueOverNeutralBackground() {
        let pixels = Array(repeating: Self.darkGray, count: 300)
            + Array(repeating: Self.white, count: 200)
            + Array(repeating: Self.vividBlue, count: 60)
            + Array(repeating: Self.dullRed, count: 20)

        let accent = ArtworkAccent.accent(from: pixels)

        #expect(abs(accent.hue - Self.vividBlue.hue) < 0.02)
        #expect(accent.blue > accent.red)
    }

    @Test func brightensDarkAccentsForBlackBackground() {
        let darkGreen = RGBColor(red: 0.05, green: 0.3, blue: 0.1)

        let accent = ArtworkAccent.accent(from: Array(repeating: darkGreen, count: 50))

        #expect(accent.brightness >= 0.7)
        #expect(abs(accent.hue - darkGreen.hue) < 0.02)
    }

    @Test func fallsBackToNeutralForGrayscaleArtwork() {
        let pixels = Array(repeating: Self.darkGray, count: 100) + Array(repeating: Self.white, count: 100)

        #expect(ArtworkAccent.accent(from: pixels) == ArtworkAccent.neutral)
    }

    @Test func roundTripsThroughHueSaturationBrightness() {
        let color = RGBColor(red: 0.2, green: 0.6, blue: 0.9)

        let rebuilt = RGBColor(hue: color.hue, saturation: color.saturation, brightness: color.brightness)

        #expect(abs(rebuilt.red - color.red) < 0.001)
        #expect(abs(rebuilt.green - color.green) < 0.001)
        #expect(abs(rebuilt.blue - color.blue) < 0.001)
    }
}
