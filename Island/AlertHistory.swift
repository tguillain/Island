import Foundation
import Observation
import os

@MainActor
@Observable
final class AlertHistory {
    static let limit = 20
    private static let storageKey = "alertHistory"

    private(set) var alerts: [IslandAlert]
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let logger = Logger(subsystem: "com.tguillain.Island", category: "AlertHistory")

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        alerts = defaults.data(forKey: Self.storageKey)
            .flatMap { try? JSONDecoder().decode([IslandAlert].self, from: $0) } ?? []
    }

    func record(_ alert: IslandAlert) {
        alerts = Array(([alert] + alerts).prefix(Self.limit))
        save()
    }

    func clear() {
        alerts.removeAll()
        save()
    }

    private func save() {
        do {
            defaults.set(try JSONEncoder().encode(alerts), forKey: Self.storageKey)
        } catch {
            logger.error("Alert history could not be saved: \(error.localizedDescription, privacy: .public)")
        }
    }
}
