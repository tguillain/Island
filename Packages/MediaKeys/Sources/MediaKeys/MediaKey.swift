public enum MediaKey: Sendable, Equatable {
    case volumeUp
    case volumeDown
    case mute
    case brightnessUp
    case brightnessDown

    init?(keyCode: Int) {
        switch keyCode {
        case 0:
            self = .volumeUp
        case 1:
            self = .volumeDown
        case 2:
            self = .brightnessUp
        case 3:
            self = .brightnessDown
        case 7:
            self = .mute
        default:
            return nil
        }
    }

    public var isVolumeKey: Bool {
        switch self {
        case .volumeUp, .volumeDown, .mute:
            true
        case .brightnessUp, .brightnessDown:
            false
        }
    }

    var direction: Double {
        switch self {
        case .volumeUp, .brightnessUp:
            1
        case .volumeDown, .brightnessDown:
            -1
        case .mute:
            0
        }
    }
}
