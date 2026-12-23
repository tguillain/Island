import AudioOutput

struct LevelHUD: Equatable {
    enum Kind: Equatable {
        case volume
        case brightness
    }

    let kind: Kind
    let level: Double
    let isMuted: Bool

    init(volume: VolumeState) {
        kind = .volume
        level = volume.level
        isMuted = volume.isMuted
    }

    init(brightness: Double) {
        kind = .brightness
        level = brightness
        isMuted = false
    }

    var displayedLevel: Double {
        isMuted ? 0 : level
    }

    var symbolName: String {
        switch kind {
        case .brightness:
            level < 0.5 ? "sun.min" : "sun.max"
        case .volume where displayedLevel == 0:
            "speaker.slash"
        case .volume where displayedLevel < 0.34:
            "speaker.wave.1"
        case .volume where displayedLevel < 0.67:
            "speaker.wave.2"
        case .volume:
            "speaker.wave.3"
        }
    }
}
