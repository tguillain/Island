public struct MediaKeyPress: Sendable, Equatable {
    static let stepsPerLevel = 16.0
    static let fineStepsPerLevel = 64.0

    private static let keyDownState = 0x0A
    private static let keyUpState = 0x0B

    public let key: MediaKey
    public let isKeyDown: Bool
    public let isFineStep: Bool

    public init(key: MediaKey, isKeyDown: Bool, isFineStep: Bool) {
        self.key = key
        self.isKeyDown = isKeyDown
        self.isFineStep = isFineStep
    }

    init?(data1: Int, isFineStep: Bool) {
        let state = (data1 & 0xFF00) >> 8
        guard let key = MediaKey(keyCode: (data1 & 0xFFFF_0000) >> 16),
              state == Self.keyDownState || state == Self.keyUpState else {
            return nil
        }
        self.init(key: key, isKeyDown: state == Self.keyDownState, isFineStep: isFineStep)
    }

    public func adjusted(_ level: Double) -> Double {
        let steps = isFineStep ? Self.fineStepsPerLevel : Self.stepsPerLevel
        let current = (min(max(level, 0), 1) * steps).rounded()
        return min(max((current + key.direction) / steps, 0), 1)
    }
}
