import AppKit
import os

@MainActor
public struct ShelfDropHandler {
    private let store: ShelfStore
    private let logger = Logger(subsystem: "com.tguillain.Island", category: "Shelf")

    public init(store: ShelfStore) {
        self.store = store
    }

    @discardableResult
    public func handle(_ urls: [URL], action: ShelfDropAction) -> Bool {
        let fileURLs = urls.filter(\.isFileURL)
        guard !fileURLs.isEmpty else {
            return false
        }
        switch action {
        case .keep:
            return store.add(fileURLs) != nil
        case .airDrop:
            return Self.sendViaAirDrop(fileURLs)
        case .zip:
            zipAndKeep(fileURLs)
            return true
        }
    }

    @discardableResult
    public static func sendViaAirDrop(_ urls: [URL]) -> Bool {
        guard let service = NSSharingService(named: .sendViaAirDrop), service.canPerform(withItems: urls) else {
            return false
        }
        NSApplication.shared.activate()
        service.perform(withItems: urls)
        return true
    }

    private func zipAndKeep(_ urls: [URL]) {
        let archiver = ShelfArchiver(directory: store.archiveDirectory)
        let store = store
        let logger = logger
        Task {
            do {
                store.add([try await archiver.archive(urls)])
            } catch {
                logger.error("Zipping shelf files failed: \(String(describing: error), privacy: .public)")
            }
        }
    }
}
