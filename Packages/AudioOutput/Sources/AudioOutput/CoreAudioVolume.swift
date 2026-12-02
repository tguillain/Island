import AudioToolbox
import CoreAudio

enum CoreAudioVolume {
    static var levelAddress: AudioObjectPropertyAddress {
        outputAddress(kAudioHardwareServiceDeviceProperty_VirtualMainVolume)
    }

    static var muteAddress: AudioObjectPropertyAddress {
        outputAddress(kAudioDevicePropertyMute)
    }

    static func state(of deviceID: AudioDeviceID) -> VolumeState? {
        var address = levelAddress
        guard AudioObjectHasProperty(deviceID, &address) else {
            return nil
        }
        var level = Float32(0)
        var size = UInt32(MemoryLayout<Float32>.size)
        guard AudioObjectGetPropertyData(deviceID, &address, 0, nil, &size, &level) == noErr else {
            return nil
        }
        return VolumeState(level: Double(level), isMuted: isMuted(deviceID))
    }

    static func canSetLevel(of deviceID: AudioDeviceID) -> Bool {
        var address = levelAddress
        var isSettable = DarwinBoolean(false)
        guard AudioObjectHasProperty(deviceID, &address),
              AudioObjectIsPropertySettable(deviceID, &address, &isSettable) == noErr else {
            return false
        }
        return isSettable.boolValue
    }

    static func setLevel(_ level: Double, of deviceID: AudioDeviceID) -> Bool {
        var address = levelAddress
        var value = Float32(min(max(level, 0), 1))
        let size = UInt32(MemoryLayout<Float32>.size)
        return AudioObjectSetPropertyData(deviceID, &address, 0, nil, size, &value) == noErr
    }

    @discardableResult
    static func setMuted(_ isMuted: Bool, of deviceID: AudioDeviceID) -> Bool {
        var address = muteAddress
        guard AudioObjectHasProperty(deviceID, &address) else {
            return false
        }
        var value = UInt32(isMuted ? 1 : 0)
        let size = UInt32(MemoryLayout<UInt32>.size)
        return AudioObjectSetPropertyData(deviceID, &address, 0, nil, size, &value) == noErr
    }

    private static func isMuted(_ deviceID: AudioDeviceID) -> Bool {
        var address = muteAddress
        guard AudioObjectHasProperty(deviceID, &address) else {
            return false
        }
        var value = UInt32(0)
        var size = UInt32(MemoryLayout<UInt32>.size)
        return AudioObjectGetPropertyData(deviceID, &address, 0, nil, &size, &value) == noErr && value != 0
    }

    private static func outputAddress(_ selector: AudioObjectPropertySelector) -> AudioObjectPropertyAddress {
        AudioObjectPropertyAddress(mSelector: selector, mScope: kAudioDevicePropertyScopeOutput, mElement: kAudioObjectPropertyElementMain)
    }
}
