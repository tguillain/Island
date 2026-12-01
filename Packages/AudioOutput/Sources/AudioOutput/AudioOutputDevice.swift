import CoreAudio

public enum AudioTransport: Sendable, Equatable {
    case builtIn
    case bluetooth
    case usb
    case display
    case airPlay
    case virtual
    case aggregate
    case other

    init(code: UInt32) {
        switch code {
        case kAudioDeviceTransportTypeBuiltIn:
            self = .builtIn
        case kAudioDeviceTransportTypeBluetooth, kAudioDeviceTransportTypeBluetoothLE:
            self = .bluetooth
        case kAudioDeviceTransportTypeUSB, kAudioDeviceTransportTypeThunderbolt, kAudioDeviceTransportTypeFireWire:
            self = .usb
        case kAudioDeviceTransportTypeHDMI, kAudioDeviceTransportTypeDisplayPort:
            self = .display
        case kAudioDeviceTransportTypeAirPlay:
            self = .airPlay
        case kAudioDeviceTransportTypeVirtual:
            self = .virtual
        case kAudioDeviceTransportTypeAggregate, kAudioDeviceTransportTypeAutoAggregate:
            self = .aggregate
        default:
            self = .other
        }
    }

    var isUserFacing: Bool {
        switch self {
        case .virtual, .aggregate:
            false
        case .builtIn, .bluetooth, .usb, .display, .airPlay, .other:
            true
        }
    }
}

public struct AudioOutputDevice: Identifiable, Sendable, Equatable {
    public let id: AudioDeviceID
    public let name: String
    public let transport: AudioTransport

    public init(id: AudioDeviceID, name: String, transport: AudioTransport) {
        self.id = id
        self.name = name
        self.transport = transport
    }

    public var symbolName: String {
        switch transport {
        case .builtIn:
            "laptopcomputer"
        case .bluetooth:
            Self.bluetoothSymbol(for: name)
        case .usb:
            "hifispeaker"
        case .display:
            "display"
        case .airPlay:
            "airplayaudio"
        case .virtual, .aggregate, .other:
            "speaker.wave.2"
        }
    }

    private static func bluetoothSymbol(for name: String) -> String {
        let lowercased = name.lowercased()
        if lowercased.contains("airpods max") {
            return "airpodsmax"
        }
        if lowercased.contains("airpods pro") {
            return "airpodspro"
        }
        if lowercased.contains("airpods") {
            return "airpods"
        }
        if lowercased.contains("homepod") {
            return "homepod"
        }
        return "headphones"
    }
}
