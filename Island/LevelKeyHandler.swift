import AudioOutput
import DisplayBrightness
import MediaKeys

@MainActor
final class LevelKeyHandler {
    private let audioOutput: AudioOutputController
    private let brightness = BuiltInDisplayBrightness()
    private let show: (LevelHUD) -> Void

    init(audioOutput: AudioOutputController, show: @escaping (LevelHUD) -> Void) {
        self.audioOutput = audioOutput
        self.show = show
    }

    func handle(_ press: MediaKeyPress) -> Bool {
        if press.key.isVolumeKey {
            return handleVolume(press)
        }
        return handleBrightness(press)
    }

    private func handleVolume(_ press: MediaKeyPress) -> Bool {
        guard audioOutput.canSetVolume, let current = audioOutput.volume else {
            return false
        }
        guard press.isKeyDown else {
            return true
        }
        let updated = press.key == .mute ? audioOutput.toggleMute() : audioOutput.setVolume(press.adjusted(current.level))
        show(LevelHUD(volume: updated ?? current))
        return true
    }

    private func handleBrightness(_ press: MediaKeyPress) -> Bool {
        guard let brightness, let current = brightness.level else {
            return false
        }
        guard press.isKeyDown else {
            return true
        }
        show(LevelHUD(brightness: brightness.setLevel(press.adjusted(current)) ?? current))
        return true
    }
}
