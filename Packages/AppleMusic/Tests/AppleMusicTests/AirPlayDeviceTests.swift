import Testing
@testable import AppleMusic

struct AirPlayDeviceTests {
    private static let mac = AirPlayDevice(id: "0000000000000000", name: "MacBook Pro", kind: .computer, isAvailable: true, isSelected: true)
    private static let homePod = AirPlayDevice(id: "AAAA", name: "HomePod salon", kind: .homePod, isAvailable: true, isSelected: false)
    private static let appleTV = AirPlayDevice(id: "BBBB", name: "Apple TV", kind: .appleTV, isAvailable: true, isSelected: false)

    @Test func parsesScriptValues() {
        let device = AirPlayDevice(values: ["0000000000000000", "Thomas’s MacBook Pro", "computer", "true", "true"])

        #expect(device == AirPlayDevice(id: "0000000000000000", name: "Thomas’s MacBook Pro", kind: .computer, isAvailable: true, isSelected: true))
        #expect(AirPlayDevice(values: ["", "x", "computer", "true", "true"]) == nil)
        #expect(AirPlayDevice(values: ["AAAA"]) == nil)
    }

    @Test(arguments: [
        ("computer", AirPlayDevice.Kind.computer, "laptopcomputer"),
        ("HomePod", .homePod, "homepod"),
        ("Apple TV", .appleTV, "appletv"),
        ("TV", .television, "tv"),
        ("AirPort Express", .speaker, "hifispeaker"),
        ("AirPlay device", .speaker, "hifispeaker"),
    ])
    func mapsKindsToSymbols(raw: String, kind: AirPlayDevice.Kind, symbol: String) {
        let device = AirPlayDevice(id: "1", name: "x", kind: AirPlayDevice.Kind(scriptValue: raw), isAvailable: true, isSelected: false)

        #expect(device.kind == kind)
        #expect(device.symbolName == symbol)
    }

    @Test func addingASpeakerKeepsTheMacPlaying() {
        let selection = AirPlayDevice.selection(afterToggling: Self.homePod, in: [Self.mac, Self.homePod, Self.appleTV])

        #expect(selection == ["0000000000000000", "AAAA"])
    }

    @Test func removingTheLastSpeakerFallsBackToTheMac() {
        let homePodOn = AirPlayDevice(id: "AAAA", name: "HomePod salon", kind: .homePod, isAvailable: true, isSelected: true)
        let macOff = AirPlayDevice(id: "0000000000000000", name: "MacBook Pro", kind: .computer, isAvailable: true, isSelected: false)

        #expect(AirPlayDevice.selection(afterToggling: homePodOn, in: [macOff, homePodOn]) == ["0000000000000000"])
    }

    @Test func speakersCanPlayTogetherWithoutTheMac() {
        let homePodOn = AirPlayDevice(id: "AAAA", name: "HomePod salon", kind: .homePod, isAvailable: true, isSelected: true)
        let macOff = AirPlayDevice(id: "0000000000000000", name: "MacBook Pro", kind: .computer, isAvailable: true, isSelected: false)

        #expect(AirPlayDevice.selection(afterToggling: Self.appleTV, in: [macOff, homePodOn, Self.appleTV]) == ["AAAA", "BBBB"])
    }
}
