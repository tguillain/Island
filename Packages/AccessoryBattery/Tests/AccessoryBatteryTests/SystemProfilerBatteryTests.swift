import Foundation
import Testing
@testable import AccessoryBattery

struct SystemProfilerBatteryTests {
    private static let report = Data(#"""
    {"SPBluetoothDataType":[{
      "controller_properties":{"controller_state":"attrib_on"},
      "device_connected":[
        {"AirPods Pro de Thomas":{"device_batteryLevelCase":"63 %","device_batteryLevelLeft":"75 %","device_batteryLevelRight":"71 %","device_minorType":"Headphones"}},
        {"AirPods Max":{"device_batteryLevelMain":"40%","device_minorType":"Headphones"}},
        {"Magic Keyboard":{"device_minorType":"Keyboard"}}
      ],
      "device_not_connected":[
        {"Old AirPods":{"device_batteryLevelLeft":"10%"}}
      ]
    }]}
    """#.utf8)

    @Test func readsConnectedAccessoriesWithLevels() {
        let batteries = SystemProfilerBattery.batteries(fromJSON: Self.report)

        #expect(batteries.map(\.name).sorted() == ["AirPods Max", "AirPods Pro de Thomas"])
    }

    @Test func parsesLocalizedPercentages() {
        let airPods = SystemProfilerBattery.batteries(fromJSON: Self.report).first { $0.name == "AirPods Pro de Thomas" }

        #expect(airPods == AccessoryBattery(name: "AirPods Pro de Thomas", left: 75, right: 71, chargingCase: 63, main: nil))
        #expect(airPods?.headphones == 71)
        #expect(SystemProfilerBattery.percentage(from: "100\u{00A0}%") == 100)
        #expect(SystemProfilerBattery.percentage(from: nil) == nil)
    }

    @Test func usesTheMainLevelForSingleHeadphones() {
        let max = SystemProfilerBattery.batteries(fromJSON: Self.report).first { $0.name == "AirPods Max" }

        #expect(max?.headphones == 40)
        #expect(max?.chargingCase == nil)
    }

    @Test func ignoresMalformedReports() {
        #expect(SystemProfilerBattery.batteries(fromJSON: Data("nope".utf8)).isEmpty)
    }
}
