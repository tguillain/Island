import Foundation
import Testing
@testable import FileShelf

struct ShelfArchiverTests {
    private static func makeDirectory() throws -> URL {
        let directory = FileManager.default.temporaryDirectory.appending(path: "ShelfArchiverTests-\(UUID().uuidString)", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory
    }

    private static func listing(of archive: URL) throws -> [String] {
        let process = Process()
        let output = Pipe()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/unzip")
        process.arguments = ["-Z1", archive.path]
        process.standardOutput = output
        try process.run()
        process.waitUntilExit()
        let text = String(decoding: output.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
        return text.split(separator: "\n").map(String.init).sorted()
    }

    @Test func zipsASingleFileUnderItsOwnName() async throws {
        let workspace = try Self.makeDirectory()
        defer { try? FileManager.default.removeItem(at: workspace) }
        let file = workspace.appending(path: "report.pdf")
        try Data("pdf".utf8).write(to: file)

        let archive = try await ShelfArchiver(directory: workspace.appending(path: "out")).archive([file])

        #expect(archive.lastPathComponent == "report.zip")
        #expect(try Self.listing(of: archive) == ["report.pdf"])
    }

    @Test func zipsSeveralFilesIntoOneFolder() async throws {
        let workspace = try Self.makeDirectory()
        defer { try? FileManager.default.removeItem(at: workspace) }
        let first = workspace.appending(path: "a.txt")
        let second = workspace.appending(path: "b.txt")
        try Data("a".utf8).write(to: first)
        try Data("b".utf8).write(to: second)
        let date = Date(timeIntervalSince1970: 0)

        let archive = try await ShelfArchiver(directory: workspace.appending(path: "out")).archive([first, second], at: date)

        let folder = ShelfArchiver.archiveName(for: [first, second], date: date).replacingOccurrences(of: ".zip", with: "")
        #expect(try Self.listing(of: archive) == ["\(folder)/", "\(folder)/a.txt", "\(folder)/b.txt"])
    }

    @Test func refusesAnEmptySelection() async {
        await #expect(throws: ShelfArchiverError.nothingToArchive) {
            try await ShelfArchiver(directory: FileManager.default.temporaryDirectory).archive([])
        }
    }
}
