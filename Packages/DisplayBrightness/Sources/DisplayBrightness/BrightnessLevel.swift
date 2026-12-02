enum BrightnessLevel {
    static func clamped(_ level: Double) -> Double {
        min(max(level, 0), 1)
    }
}
