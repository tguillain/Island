import Foundation

struct RGBColor: Sendable, Equatable {
    let red: Double
    let green: Double
    let blue: Double

    init(red: Double, green: Double, blue: Double) {
        self.red = red
        self.green = green
        self.blue = blue
    }

    init(hue: Double, saturation: Double, brightness: Double) {
        let sector = (hue - hue.rounded(.down)) * 6
        let index = Int(sector) % 6
        let fraction = sector - Double(Int(sector))
        let low = brightness * (1 - saturation)
        let falling = brightness * (1 - saturation * fraction)
        let rising = brightness * (1 - saturation * (1 - fraction))
        let channels = [
            (brightness, rising, low),
            (falling, brightness, low),
            (low, brightness, rising),
            (low, falling, brightness),
            (rising, low, brightness),
            (brightness, low, falling),
        ][index]
        self.init(red: channels.0, green: channels.1, blue: channels.2)
    }

    var brightness: Double {
        max(red, green, blue)
    }

    var saturation: Double {
        let maximum = brightness
        return maximum == 0 ? 0 : (maximum - min(red, green, blue)) / maximum
    }

    var hue: Double {
        let maximum = brightness
        let delta = maximum - min(red, green, blue)
        guard delta > 0 else {
            return 0
        }
        let sector: Double
        if maximum == red {
            sector = (green - blue) / delta
        } else if maximum == green {
            sector = (blue - red) / delta + 2
        } else {
            sector = (red - green) / delta + 4
        }
        let normalized = sector / 6
        return normalized < 0 ? normalized + 1 : normalized
    }
}
