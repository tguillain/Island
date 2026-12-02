import Testing
@testable import PowerSource

struct BatteryStatusTests {
    @Test func parsesInternalBattery() {
        let status = BatteryStatus(description: [
            "Type": "InternalBattery",
            "Is Present": true,
            "Current Capacity": 82,
            "Max Capacity": 100,
            "Power Source State": "AC Power",
            "Is Charging": true,
            "Is Charged": false,
        ])

        #expect(status == BatteryStatus(level: 0.82, isPluggedIn: true, isCharging: true, isCharged: false))
        #expect(status?.percentage == 82)
    }

    @Test func ignoresOtherPowerSources() {
        #expect(BatteryStatus(description: ["Type": "UPS", "Current Capacity": 50, "Max Capacity": 100]) == nil)
        #expect(BatteryStatus(description: ["Type": "InternalBattery", "Is Present": false, "Current Capacity": 50, "Max Capacity": 100]) == nil)
        #expect(BatteryStatus(description: ["Type": "InternalBattery", "Current Capacity": 50, "Max Capacity": 0]) == nil)
    }
}
