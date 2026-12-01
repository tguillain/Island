import Foundation
import Testing
@testable import FileShelf

@MainActor
struct ShelfStoreTests {
    private final class FakeFiles {
        var existing: Set<String>

        init(_ paths: [String]) {
            existing = Set(paths)
        }

        func exists(_ url: URL) -> Bool {
            existing.contains(url.path)
        }
    }

    private static func defaults() -> UserDefaults {
        let suite = "ShelfStoreTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite) ?? .standard
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    private static func file(_ path: String) -> URL {
        URL(fileURLWithPath: path)
    }

    @Test func addsNewestFirstAndSkipsDuplicates() {
        let files = FakeFiles(["/tmp/a.pdf", "/tmp/b.png"])
        let store = ShelfStore(defaults: Self.defaults(), fileExists: files.exists)

        #expect(store.add([Self.file("/tmp/a.pdf")]) == 1)
        #expect(store.add([Self.file("/tmp/b.png"), Self.file("/tmp/./a.pdf"), Self.file("/tmp/b.png")]) == 1)

        #expect(store.items.map(\.name) == ["b.png", "a.pdf"])
    }

    @Test func ignoresMissingFilesAndRemoteURLs() {
        let store = ShelfStore(defaults: Self.defaults(), fileExists: FakeFiles(["/tmp/a.pdf"]).exists)

        let added = store.add([Self.file("/tmp/missing.txt"), URL(string: "https://example.com/a.pdf")!])

        #expect(added == 0)
        #expect(store.items.isEmpty)
    }

    @Test func keepsTheNewestItemsWithinTheLimit() {
        let paths = (0...ShelfStore.maximumItems).map { "/tmp/file-\($0)" }
        let store = ShelfStore(defaults: Self.defaults(), fileExists: FakeFiles(paths).exists)

        for path in paths {
            store.add([Self.file(path)])
        }

        #expect(store.items.count == ShelfStore.maximumItems)
        #expect(store.items.first?.name == "file-\(ShelfStore.maximumItems)")
        #expect(!store.items.contains { $0.name == "file-0" })
    }

    @Test func persistsAcrossLaunchesAndDropsDeletedFiles() {
        let defaults = Self.defaults()
        let files = FakeFiles(["/tmp/a.pdf", "/tmp/b.png"])
        let first = ShelfStore(defaults: defaults, fileExists: files.exists)
        first.add([Self.file("/tmp/a.pdf"), Self.file("/tmp/b.png")])

        files.existing.remove("/tmp/a.pdf")
        let relaunched = ShelfStore(defaults: defaults, fileExists: files.exists)

        #expect(relaunched.items.map(\.name) == ["b.png"])
    }

    @Test func removesAndClearsItems() throws {
        let store = ShelfStore(defaults: Self.defaults(), fileExists: FakeFiles(["/tmp/a.pdf", "/tmp/b.png"]).exists)
        store.add([Self.file("/tmp/a.pdf"), Self.file("/tmp/b.png")])

        store.remove(try #require(store.items.first))
        #expect(store.items.map(\.name) == ["b.png"])

        store.clear()
        #expect(store.items.isEmpty)
    }
}
