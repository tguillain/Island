import Foundation
import Observation
import ServiceManagement
import os

@MainActor
@Observable
final class LaunchAtLogin {
    private static let firstLaunchKey = "hasConfiguredLaunchAtLogin"

    private(set) var isEnabled: Bool
    @ObservationIgnored private let service = SMAppService.mainApp
    @ObservationIgnored private let logger = Logger(subsystem: "com.tguillain.Island", category: "LaunchAtLogin")

    init() {
        isEnabled = SMAppService.mainApp.status == .enabled
    }

    #if DEBUG
    /// A fixed state for sample renderings.
    init(sample isEnabled: Bool) {
        self.isEnabled = isEnabled
    }
    #endif

    func enableOnFirstLaunch(defaults: UserDefaults = .standard) {
        guard !defaults.bool(forKey: Self.firstLaunchKey) else {
            return
        }
        defaults.set(true, forKey: Self.firstLaunchKey)
        setEnabled(true)
    }

    func setEnabled(_ enabled: Bool) {
        do {
            if enabled {
                try service.register()
            } else {
                try service.unregister()
            }
        } catch {
            logger.error("Launch at login change failed: \(error.localizedDescription, privacy: .public)")
        }
        isEnabled = service.status == .enabled
    }
}
