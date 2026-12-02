public struct VolumeState: Sendable, Equatable {
    public let level: Double
    public let isMuted: Bool

    public init(level: Double, isMuted: Bool) {
        self.level = min(max(level, 0), 1)
        self.isMuted = isMuted
    }

    public var audibleLevel: Double {
        isMuted ? 0 : level
    }
}
