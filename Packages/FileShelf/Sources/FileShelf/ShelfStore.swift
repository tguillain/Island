import Foundation
import Observation

@MainActor
@Observable
public final class ShelfStore {
    public static let maximumStacks = 12
    static let storageKey = "fileShelfStacks"
    static let legacyStorageKey = "fileShelfItems"

    public private(set) var stacks: [ShelfStack] = []
    @ObservationIgnored public var retention: ShelfRetention = .day {
        didSet { pruneExpired() }
    }
    @ObservationIgnored let archiveDirectory: URL
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let fileExists: (URL) -> Bool
    @ObservationIgnored private let now: () -> Date
    @ObservationIgnored private let removeFile: (URL) -> Void
    @ObservationIgnored private var expiryTask: Task<Void, Never>?

    public convenience init() {
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        self.init(
            defaults: .standard,
            archiveDirectory: support.appending(path: "Island/Shelf Archives", directoryHint: .isDirectory),
            fileExists: { FileManager.default.fileExists(atPath: $0.path) },
            removeFile: { try? FileManager.default.removeItem(at: $0) },
            now: Date.init
        )
    }

    public convenience init(defaults: UserDefaults, archiveDirectory: URL, now: @escaping () -> Date = Date.init) {
        self.init(
            defaults: defaults,
            archiveDirectory: archiveDirectory,
            fileExists: { FileManager.default.fileExists(atPath: $0.path) },
            now: now
        )
    }

    init(
        defaults: UserDefaults,
        archiveDirectory: URL,
        fileExists: @escaping (URL) -> Bool,
        removeFile: @escaping (URL) -> Void = { _ in },
        now: @escaping () -> Date
    ) {
        self.defaults = defaults
        self.archiveDirectory = archiveDirectory
        self.fileExists = fileExists
        self.removeFile = removeFile
        self.now = now
        stacks = Self.load(from: defaults, now: now())
        pruneMissingFiles()
        pruneExpired()
    }

    public var fileCount: Int {
        stacks.reduce(0) { $0 + $1.files.count }
    }

    @discardableResult
    public func add(_ urls: [URL]) -> ShelfStack? {
        var seenPaths = Set<String>()
        let files = urls
            .filter(\.isFileURL)
            .map(\.standardizedFileURL)
            .filter(fileExists)
            .map { ShelfFile(id: UUID(), url: $0) }
            .filter { seenPaths.insert($0.normalizedPath).inserted }
        guard !files.isEmpty else {
            return nil
        }
        detach(paths: seenPaths)
        let stack = ShelfStack(id: UUID(), files: files, addedAt: now())
        let kept = [stack] + stacks
        kept.dropFirst(Self.maximumStacks).forEach(deleteOwnedArchives)
        stacks = Array(kept.prefix(Self.maximumStacks))
        save()
        return stack
    }

    public func remove(_ stack: ShelfStack) {
        stacks.removeAll { $0.id == stack.id }
        deleteOwnedArchives(of: stack)
        save()
    }

    public func remove(_ file: ShelfFile, from stack: ShelfStack) {
        guard let index = stacks.firstIndex(where: { $0.id == stack.id }) else {
            return
        }
        stacks[index].files.removeAll { $0.id == file.id }
        deleteOwnedArchive(file.url)
        if stacks[index].files.isEmpty {
            stacks.remove(at: index)
        }
        save()
    }

    public func clear() {
        stacks.forEach(deleteOwnedArchives)
        stacks.removeAll()
        save()
    }

    public func pruneMissingFiles() {
        let pruned = stacks
            .map { stack in ShelfStack(id: stack.id, files: stack.files.filter { fileExists($0.url) }, addedAt: stack.addedAt) }
            .filter { !$0.files.isEmpty }
        guard pruned != stacks else {
            return
        }
        stacks = pruned
        save()
    }

    public func pruneExpired() {
        guard let interval = retention.interval else {
            return
        }
        let cutoff = now().addingTimeInterval(-interval)
        let expired = stacks.filter { $0.addedAt < cutoff }
        guard !expired.isEmpty else {
            return
        }
        expired.forEach(deleteOwnedArchives)
        stacks.removeAll { $0.addedAt < cutoff }
        save()
    }

    public func startExpiryTimer() {
        expiryTask?.cancel()
        expiryTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(60))
                self?.pruneMissingFiles()
                self?.pruneExpired()
            }
        }
    }

    private func detach(paths: Set<String>) {
        stacks = stacks
            .map { stack in ShelfStack(id: stack.id, files: stack.files.filter { !paths.contains($0.normalizedPath) }, addedAt: stack.addedAt) }
            .filter { !$0.files.isEmpty }
    }

    private func deleteOwnedArchives(of stack: ShelfStack) {
        stack.files.forEach { deleteOwnedArchive($0.url) }
    }

    private func deleteOwnedArchive(_ url: URL) {
        guard url.standardizedFileURL.path.hasPrefix(archiveDirectory.standardizedFileURL.path) else {
            return
        }
        removeFile(url)
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(stacks) else {
            return
        }
        defaults.set(data, forKey: Self.storageKey)
    }

    private static func load(from defaults: UserDefaults, now: Date) -> [ShelfStack] {
        if let data = defaults.data(forKey: storageKey) {
            return (try? JSONDecoder().decode([ShelfStack].self, from: data)) ?? []
        }
        guard let legacy = defaults.data(forKey: legacyStorageKey) else {
            return []
        }
        defaults.removeObject(forKey: legacyStorageKey)
        let files = (try? JSONDecoder().decode([ShelfFile].self, from: legacy)) ?? []
        return files.map { ShelfStack(id: UUID(), files: [$0], addedAt: now) }
    }
}
