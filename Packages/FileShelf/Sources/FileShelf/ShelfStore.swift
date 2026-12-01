import Foundation
import Observation

@MainActor
@Observable
public final class ShelfStore {
    public static let maximumItems = 20
    static let storageKey = "fileShelfItems"

    public private(set) var items: [ShelfItem] = []
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let fileExists: (URL) -> Bool

    public convenience init() {
        self.init(defaults: .standard) { FileManager.default.fileExists(atPath: $0.path) }
    }

    init(defaults: UserDefaults, fileExists: @escaping (URL) -> Bool) {
        self.defaults = defaults
        self.fileExists = fileExists
        items = Self.load(from: defaults)
        pruneMissingFiles()
    }

    @discardableResult
    public func add(_ urls: [URL], at date: Date = Date()) -> Int {
        let knownPaths = Set(items.map(\.normalizedPath))
        var seenPaths = knownPaths
        let newItems = urls
            .filter { $0.isFileURL && fileExists($0) }
            .compactMap { url -> ShelfItem? in
                let item = ShelfItem(id: UUID(), url: url, addedAt: date)
                return seenPaths.insert(item.normalizedPath).inserted ? item : nil
            }
        guard !newItems.isEmpty else {
            return 0
        }
        items = Array((newItems + items).prefix(Self.maximumItems))
        save()
        return newItems.count
    }

    public func remove(_ item: ShelfItem) {
        items.removeAll { $0.id == item.id }
        save()
    }

    public func clear() {
        items.removeAll()
        save()
    }

    public func pruneMissingFiles() {
        let existing = items.filter { fileExists($0.url) }
        guard existing.count != items.count else {
            return
        }
        items = existing
        save()
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(items) else {
            return
        }
        defaults.set(data, forKey: Self.storageKey)
    }

    private static func load(from defaults: UserDefaults) -> [ShelfItem] {
        guard let data = defaults.data(forKey: storageKey) else {
            return []
        }
        return (try? JSONDecoder().decode([ShelfItem].self, from: data)) ?? []
    }
}
