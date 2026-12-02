import CoreFoundation
import IOKit.ps
import Observation

@MainActor
@Observable
public final class PowerSourceMonitor {
    public private(set) var battery: BatteryStatus?
    @ObservationIgnored public var onEvent: ((BatteryEvent) -> Void)?
    @ObservationIgnored private var source: CFRunLoopSource?

    public init() {}

    public func start() {
        battery = Self.readBattery()
        guard source == nil else {
            return
        }
        let context = Unmanaged.passUnretained(self).toOpaque()
        guard let source = IOPSNotificationCreateRunLoopSource(powerSourceChanged, context)?.takeRetainedValue() else {
            return
        }
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        self.source = source
    }

    public func stop() {
        if let source {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes)
        }
        source = nil
    }

    fileprivate func refresh() {
        let previous = battery
        battery = Self.readBattery()
        guard let previous, let battery, let event = BatteryEvent(from: previous, to: battery) else {
            return
        }
        onEvent?(event)
    }

    private static func readBattery() -> BatteryStatus? {
        guard let info = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let sources = IOPSCopyPowerSourcesList(info)?.takeRetainedValue() as? [CFTypeRef] else {
            return nil
        }
        return sources.lazy.compactMap { source in
            IOPSGetPowerSourceDescription(info, source)?.takeUnretainedValue() as? [String: Any]
        }
        .compactMap(BatteryStatus.init(description:))
        .first
    }
}

private func powerSourceChanged(context: UnsafeMutableRawPointer?) {
    guard let context else {
        return
    }
    let monitor = Unmanaged<PowerSourceMonitor>.fromOpaque(context).takeUnretainedValue()
    MainActor.assumeIsolated { monitor.refresh() }
}
