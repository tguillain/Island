import CoreAudio
import Testing
@testable import AudioOutput

struct AudioOutputDeviceTests {
    @Test(arguments: [
        (kAudioDeviceTransportTypeBuiltIn, AudioTransport.builtIn),
        (kAudioDeviceTransportTypeBluetooth, .bluetooth),
        (kAudioDeviceTransportTypeBluetoothLE, .bluetooth),
        (kAudioDeviceTransportTypeUSB, .usb),
        (kAudioDeviceTransportTypeHDMI, .display),
        (kAudioDeviceTransportTypeDisplayPort, .display),
        (kAudioDeviceTransportTypeAirPlay, .airPlay),
        (kAudioDeviceTransportTypeVirtual, .virtual),
        (kAudioDeviceTransportTypeAggregate, .aggregate),
        (UInt32(0), .other),
    ])
    func mapsTransportCodes(code: UInt32, expected: AudioTransport) {
        #expect(AudioTransport(code: code) == expected)
    }

    @Test func hidesVirtualAndAggregateDevices() {
        #expect(!AudioTransport.virtual.isUserFacing)
        #expect(!AudioTransport.aggregate.isUserFacing)
        #expect(AudioTransport.bluetooth.isUserFacing)
        #expect(AudioTransport.builtIn.isUserFacing)
    }

    @Test(arguments: [
        ("AirPods Pro de Thomas", AudioTransport.bluetooth, "airpodspro"),
        ("AirPods Max", .bluetooth, "airpodsmax"),
        ("AirPods de Léa", .bluetooth, "airpods"),
        ("HomePod salon", .bluetooth, "homepod"),
        ("WH-1000XM5", .bluetooth, "headphones"),
        ("MacBook Pro Speakers", .builtIn, "laptopcomputer"),
        ("LG UltraFine", .display, "display"),
        ("Living Room", .airPlay, "airplayaudio"),
    ])
    func picksASymbolPerDevice(name: String, transport: AudioTransport, symbol: String) {
        #expect(AudioOutputDevice(id: 1, name: name, transport: transport).symbolName == symbol)
    }
}
