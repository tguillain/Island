import Foundation

public struct AccessoryBatteryReader: Sendable {
    private static let systemProfiler = "/usr/sbin/system_profiler"

    public init() {}

    public func battery(named name: String) async -> AccessoryBattery? {
        await connectedBatteries().first { $0.name == name }
    }

    public func connectedBatteries() async -> [AccessoryBattery] {
        let data = await Task.detached(priority: .utility) {
            Self.runSystemProfiler()
        }.value
        return SystemProfilerBattery.batteries(fromJSON: data)
    }

    private static func runSystemProfiler() -> Data {
        let process = Process()
        let output = Pipe()
        process.executableURL = URL(fileURLWithPath: systemProfiler)
        process.arguments = ["SPBluetoothDataType", "-json"]
        process.standardOutput = output
        process.standardError = FileHandle.nullDevice
        guard (try? process.run()) != nil else {
            return Data()
        }
        let data = output.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return data
    }
}
