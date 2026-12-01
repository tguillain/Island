import Foundation
import Testing
@testable import FileShelf

@MainActor
struct ShelfStoreTests {
    @MainActor
    private final class Environment {
        var existing: Set<String>
        var now = Date(timeIntervalSinceReferenceDate: 1_000_000)
        var removed: [String] = []
        let defaults: UserDefaults
        let archiveDirectory = URL(fileURLWithPath: "/tmp/IslandArchives", isDirectory: true)

        init(_ paths: [String]) {
            existing = Set(paths)
            let suite = "ShelfStoreTests-\(UUID().uuidString)"
            defaults = UserDefaults(suiteName: suite) ?? .standard
            defaults.removePersistentDomain(forName: suite)
        }

        func makeStore() -> ShelfStore {
            ShelfStore(
                defaults: defaults,
                archiveDirectory: archiveDirectory,
                fileExists: { self.existing.contains($0.path) },
                removeFile: { self.removed.append($0.path) },
                now: { self.now }
            )
        }
    }

    private static func files(_ paths: String...) -> [URL] {
        paths.map { URL(fileURLWithPath: $0) }
    }

    @Test func keepsFilesDroppedTogetherAsOneStack() throws {
        let store = Environment(["/tmp/a.png", "/tmp/b.png", "/tmp/c.pdf"]).makeStore()

        store.add(Self.files("/tmp/a.png", "/tmp/b.png"))
        store.add(Self.files("/tmp/c.pdf"))

        #expect(store.stacks.map(\.title) == ["c.pdf", "2 images"])
        #expect(store.fileCount == 3)
    }

    @Test func movesAFileDroppedAgainIntoTheNewStack() {
        let store = Environment(["/tmp/a.png", "/tmp/b.png"]).makeStore()
        store.add(Self.files("/tmp/a.png", "/tmp/b.png"))

        store.add(Self.files("/tmp/./a.png"))

        #expect(store.stacks.map(\.title) == ["a.png", "b.png"])
    }

    @Test func ignoresMissingFilesAndRemoteURLs() {
        let store = Environment(["/tmp/a.pdf"]).makeStore()

        let stack = store.add(Self.files("/tmp/missing.txt") + [URL(string: "https://example.com/a.pdf")!])

        #expect(stack == nil)
        #expect(store.stacks.isEmpty)
    }

    @Test func expiresOldStacksAndDeletesArchivesItCreated() {
        let environment = Environment(["/tmp/a.pdf", "/tmp/IslandArchives/a.zip"])
        let store = environment.makeStore()
        store.retention = .hour
        store.add(Self.files("/tmp/a.pdf"))
        store.add(Self.files("/tmp/IslandArchives/a.zip"))

        environment.now = environment.now.addingTimeInterval(3_601)
        store.pruneExpired()

        #expect(store.stacks.isEmpty)
        #expect(environment.removed == ["/tmp/IslandArchives/a.zip"])
    }

    @Test func keepsStacksForeverWhenAsked() {
        let environment = Environment(["/tmp/a.pdf"])
        let store = environment.makeStore()
        store.retention = .forever
        store.add(Self.files("/tmp/a.pdf"))

        environment.now = environment.now.addingTimeInterval(10 * 86_400)
        store.pruneExpired()

        #expect(store.stacks.count == 1)
    }

    @Test func persistsAndDropsMovedFilesOnRelaunch() {
        let environment = Environment(["/tmp/a.pdf", "/tmp/b.png"])
        environment.makeStore().add(Self.files("/tmp/a.pdf", "/tmp/b.png"))

        environment.existing.remove("/tmp/a.pdf")
        let relaunched = environment.makeStore()

        #expect(relaunched.stacks.map(\.title) == ["b.png"])
    }

    @Test func migratesFilesFromTheFlatShelf() throws {
        let environment = Environment(["/tmp/a.pdf", "/tmp/b.png"])
        let legacy = #"[{"id":"\#(UUID().uuidString)","url":"file:///tmp/a.pdf","addedAt":0},{"id":"\#(UUID().uuidString)","url":"file:///tmp/b.png","addedAt":0}]"#
        environment.defaults.set(Data(legacy.utf8), forKey: ShelfStore.legacyStorageKey)

        let store = environment.makeStore()

        #expect(store.stacks.map(\.title) == ["a.pdf", "b.png"])
        #expect(environment.defaults.data(forKey: ShelfStore.legacyStorageKey) == nil)
    }

    @Test func removesFilesAndEmptyStacks() throws {
        let store = Environment(["/tmp/a.png", "/tmp/b.png"]).makeStore()
        let stack = try #require(store.add(Self.files("/tmp/a.png", "/tmp/b.png")))

        store.remove(stack.files[0], from: stack)
        #expect(store.stacks.first?.files.map(\.name) == ["b.png"])

        store.remove(try #require(store.stacks.first?.files.first), from: try #require(store.stacks.first))
        #expect(store.stacks.isEmpty)
    }

    @Test func keepsTheNewestStacksWithinTheLimit() {
        let paths = (0...ShelfStore.maximumStacks).map { "/tmp/file-\($0)" }
        let store = Environment(paths).makeStore()

        for path in paths {
            store.add([URL(fileURLWithPath: path)])
        }

        #expect(store.stacks.count == ShelfStore.maximumStacks)
        #expect(store.stacks.first?.title == "file-\(ShelfStore.maximumStacks)")
    }
}
