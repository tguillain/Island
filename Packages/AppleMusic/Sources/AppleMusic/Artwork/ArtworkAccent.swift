import AppKit

enum ArtworkAccent {
    static let neutral = RGBColor(red: 0.85, green: 0.85, blue: 0.85)

    private static let hueBinCount = 12
    private static let minimumSaturation = 0.25
    private static let minimumBrightness = 0.2
    private static let minimumVisibleBrightness = 0.7
    private static let samplingSide = 24

    static func accent(from pixels: [RGBColor]) -> RGBColor {
        let colorful = pixels.filter { $0.saturation >= minimumSaturation && $0.brightness >= minimumBrightness }
        let bins = Dictionary(grouping: colorful) { min(Int($0.hue * Double(hueBinCount)), hueBinCount - 1) }
        let scored = bins.mapValues { members in members.reduce(0) { $0 + $1.saturation * $1.brightness } }
        guard let bestBin = scored.max(by: { $0.value < $1.value })?.key, let members = bins[bestBin] else {
            return neutral
        }
        return visible(weightedAverage(of: members))
    }

    static func accent(of image: NSImage) -> RGBColor {
        accent(from: pixels(of: image))
    }

    private static func weightedAverage(of colors: [RGBColor]) -> RGBColor {
        let weights = colors.map { $0.saturation * $0.brightness }
        let total = weights.reduce(0, +)
        guard total > 0 else {
            return neutral
        }
        let red = zip(colors, weights).reduce(0) { $0 + $1.0.red * $1.1 } / total
        let green = zip(colors, weights).reduce(0) { $0 + $1.0.green * $1.1 } / total
        let blue = zip(colors, weights).reduce(0) { $0 + $1.0.blue * $1.1 } / total
        return RGBColor(red: red, green: green, blue: blue)
    }

    private static func visible(_ color: RGBColor) -> RGBColor {
        RGBColor(
            hue: color.hue,
            saturation: min(color.saturation, 0.85),
            brightness: max(color.brightness, minimumVisibleBrightness)
        )
    }

    private static func pixels(of image: NSImage) -> [RGBColor] {
        guard let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
            return []
        }
        let side = samplingSide
        var buffer = [UInt8](repeating: 0, count: side * side * 4)
        let drawn = buffer.withUnsafeMutableBytes { bytes -> Bool in
            guard let context = CGContext(
                data: bytes.baseAddress,
                width: side,
                height: side,
                bitsPerComponent: 8,
                bytesPerRow: side * 4,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else {
                return false
            }
            context.interpolationQuality = .medium
            context.draw(cgImage, in: CGRect(x: 0, y: 0, width: side, height: side))
            return true
        }
        guard drawn else {
            return []
        }
        return stride(from: 0, to: buffer.count, by: 4).compactMap { offset in
            guard buffer[offset + 3] > 127 else {
                return nil
            }
            return RGBColor(
                red: Double(buffer[offset]) / 255,
                green: Double(buffer[offset + 1]) / 255,
                blue: Double(buffer[offset + 2]) / 255
            )
        }
    }
}
