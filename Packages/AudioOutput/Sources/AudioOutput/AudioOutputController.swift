import CoreAudio
import Foundation
import Observation

@MainActor
@Observable
public final class AudioOutputController {
    public private(set) var devices: [AudioOutputDevice] = []
    public private(set) var currentDeviceID: AudioDeviceID?
    public private(set) var volume: VolumeState?
    @ObservationIgnored public var onVolumeChange: ((VolumeState) -> Void)?
    @ObservationIgnored public var onDeviceConnected: ((AudioOutputDevice) -> Void)?
    @ObservationIgnored private var hasListedDevices = false
    @ObservationIgnored private var listeners: [(AudioObjectPropertyAddress, AudioObjectPropertyListenerBlock)] = []
    @ObservationIgnored private var volumeListeners: [(AudioDeviceID, AudioObjectPropertyAddress, AudioObjectPropertyListenerBlock)] = []

    @ObservationIgnored private var isPreview = false

    public init() {}

    /// Fixed devices for sample renderings: the Mac's real outputs are never read.
    public static func preview(devices: [AudioOutputDevice]) -> AudioOutputController {
        let controller = AudioOutputController()
        controller.isPreview = true
        controller.devices = devices
        controller.currentDeviceID = devices.first?.id
        return controller
    }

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
        observeVolume(of: currentDeviceID)
    }

    public func stop() {
        for (address, listener) in listeners {
            var watched = address
            AudioObjectRemovePropertyListenerBlock(AudioObjectID(kAudioObjectSystemObject), &watched, .main, listener)
        }
        listeners.removeAll()
        removeVolumeListeners()
    }

    public var canSetVolume: Bool {
        currentDeviceID.map(CoreAudioVolume.canSetLevel) ?? false
    }

    @discardableResult
    public func setVolume(_ level: Double) -> VolumeState? {
        guard let deviceID = currentDeviceID, CoreAudioVolume.canSetLevel(of: deviceID),
              CoreAudioVolume.setLevel(level, of: deviceID) else {
            return nil
        }
        if volume?.isMuted == true, level > 0 {
            CoreAudioVolume.setMuted(false, of: deviceID)
        }
        volume = CoreAudioVolume.state(of: deviceID)
        return volume
    }

    @discardableResult
    public func toggleMute() -> VolumeState? {
        guard let deviceID = currentDeviceID, let current = CoreAudioVolume.state(of: deviceID),
              CoreAudioVolume.setMuted(!current.isMuted, of: deviceID) else {
            return nil
        }
        volume = CoreAudioVolume.state(of: deviceID)
        return volume
    }

    public func select(_ device: AudioOutputDevice) {
        guard device.id != currentDeviceID, CoreAudioDevices.setDefaultOutputDevice(device.id) else {
            return
        }
        currentDeviceID = device.id
    }

    public func refresh() {
        guard !isPreview else {
            return
        }
        let previousIDs = Set(devices.map(\.id))
        devices = CoreAudioDevices.outputDevices()
        if hasListedDevices {
            devices.filter { !previousIDs.contains($0.id) }.forEach { onDeviceConnected?($0) }
        }
        hasListedDevices = true
        let deviceID = CoreAudioDevices.defaultOutputDevice()
        let deviceChanged = deviceID != currentDeviceID
        currentDeviceID = deviceID
        if deviceChanged || (deviceID != nil && volumeListeners.isEmpty) {
            observeVolume(of: deviceID)
        }
    }

    private func observeVolume(of deviceID: AudioDeviceID?) {
        removeVolumeListeners()
        volume = deviceID.flatMap(CoreAudioVolume.state)
        guard let deviceID, !listeners.isEmpty else {
            return
        }
        for address in [CoreAudioVolume.levelAddress, CoreAudioVolume.muteAddress] {
            var watched = address
            let listener: AudioObjectPropertyListenerBlock = { [weak self] _, _ in
                MainActor.assumeIsolated { self?.volumeDidChange(on: deviceID) }
            }
            if AudioObjectAddPropertyListenerBlock(deviceID, &watched, .main, listener) == noErr {
                volumeListeners.append((deviceID, address, listener))
            }
        }
    }

    private func volumeDidChange(on deviceID: AudioDeviceID) {
        guard deviceID == currentDeviceID, let state = CoreAudioVolume.state(of: deviceID), state != volume else {
            return
        }
        volume = state
        onVolumeChange?(state)
    }

    private func removeVolumeListeners() {
        for (deviceID, address, listener) in volumeListeners {
            var watched = address
            AudioObjectRemovePropertyListenerBlock(deviceID, &watched, .main, listener)
        }
        volumeListeners.removeAll()
    }
}
