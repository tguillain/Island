import Testing
@testable import PowerSource

struct BatteryEventTests {
    private func battery(_ level: Double, pluggedIn: Bool = false) -> BatteryStatus {
        BatteryStatus(level: level, isPluggedIn: pluggedIn, isCharging: pluggedIn, isCharged: false)
    }

    @Test func reportsPluggingIn() {
        #expect(BatteryEvent(from: battery(0.5), to: battery(0.5, pluggedIn: true)) == .pluggedIn(battery(0.5, pluggedIn: true)))
        #expect(BatteryEvent(from: battery(0.5, pluggedIn: true), to: battery(0.51, pluggedIn: true)) == nil)
    }

    @Test func reportsCrossingLowThresholds() {
        #expect(BatteryEvent(from: battery(0.2), to: battery(0.19)) == .low(battery(0.19)))
        #expect(BatteryEvent(from: battery(0.1), to: battery(0.09)) == .low(battery(0.09)))
        #expect(BatteryEvent(from: battery(0.19), to: battery(0.18)) == nil)
        #expect(BatteryEvent(from: battery(0.6), to: battery(0.59)) == nil)
    }

    @Test func reportsUnpluggingWhileLow() {
        #expect(BatteryEvent(from: battery(0.15, pluggedIn: true), to: battery(0.15)) == .low(battery(0.15)))
        #expect(BatteryEvent(from: battery(0.5, pluggedIn: true), to: battery(0.5)) == nil)
    }
}
