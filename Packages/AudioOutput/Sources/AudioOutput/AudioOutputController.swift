import CoreAudio
import Foundation
import Observation

@MainActor
@Observable
public final class AudioOutputController {
    public private(set) var devices: [AudioOutputDevice] = []
    public private(set) var currentDeviceID: AudioDeviceID?
    @ObservationIgnored private var listeners: [(AudioObjectPropertyAddress, AudioObjectPropertyListenerBlock)] = []

    public init() {}

    public var currentDevice: AudioOutputDevice? {
        devices.first { $0.id == currentDeviceID }
    }

    public func start() {
        refresh()
        guard listeners.isEmpty else {
            return
        }
        for address in [CoreAudioDevices.devicesAddress, CoreAudioDevices.defaultOutputAddress] {
            var watched = address
            let listener: AudioObjectPropertyListenerBlock = { [weak self] _, _ in
                MainActor.assumeIsolated { self?.refresh() }
            }
            if AudioObjectAddPropertyListenerBlock(AudioObjectID(kAudioObjectSystemObject), &watched, .main, listener) == noErr {
                listeners.append((address, listener))
            }
        }
    }

    public func stop() {
        for (address, listener) in listeners {
            var watched = address
            AudioObjectRemovePropertyListenerBlock(AudioObjectID(kAudioObjectSystemObject), &watched, .main, listener)
        }
        listeners.removeAll()
    }

    public func select(_ device: AudioOutputDevice) {
        guard device.id != currentDeviceID, CoreAudioDevices.setDefaultOutputDevice(device.id) else {
            return
        }
        currentDeviceID = device.id
    }

    public func refresh() {
        devices = CoreAudioDevices.outputDevices()
        currentDeviceID = CoreAudioDevices.defaultOutputDevice()
    }
}
