import Foundation

enum ShelfArchiverError: Error, Equatable {
    case nothingToArchive
    case dittoFailed(Int32)
}

struct ShelfArchiver: Sendable {
    let directory: URL

    func archive(_ urls: [URL], at date: Date = Date()) async throws -> URL {
        guard !urls.isEmpty else {
            throw ShelfArchiverError.nothingToArchive
        }
        let directory = directory
        return try await Task.detached(priority: .userInitiated) {
            try Self.makeArchive(of: urls, in: directory, date: date)
        }.value
    }

    static func archiveName(for urls: [URL], date: Date) -> String {
        if urls.count == 1 {
            return urls[0].deletingPathExtension().lastPathComponent + ".zip"
        }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd HH.mm.ss"
        return "Archive \(formatter.string(from: date)).zip"
    }

    private static func makeArchive(of urls: [URL], in directory: URL, date: Date) throws -> URL {
        let fileManager = FileManager.default
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        let destination = uniqueURL(for: archiveName(for: urls, date: date), in: directory)
        guard urls.count > 1 else {
            try runDitto(source: urls[0], destination: destination)
            return destination
        }
        let staging = fileManager.temporaryDirectory.appending(path: "IslandShelf-\(UUID().uuidString)", directoryHint: .isDirectory)
        let folder = staging.appending(path: destination.deletingPathExtension().lastPathComponent, directoryHint: .isDirectory)
        try fileManager.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? fileManager.removeItem(at: staging) }
        for url in urls {
            try fileManager.copyItem(at: url, to: uniqueURL(for: url.lastPathComponent, in: folder))
        }
        try runDitto(source: folder, destination: destination)
        return destination
    }

    private static func runDitto(source: URL, destination: URL) throws {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/ditto")
        let isDirectory = (try? source.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory == true
        process.arguments = ["-c", "-k", "--norsrc"] + (isDirectory ? ["--keepParent"] : []) + [source.path, destination.path]
        try process.run()
        process.waitUntilExit()
        guard process.terminationStatus == 0 else {
            throw ShelfArchiverError.dittoFailed(process.terminationStatus)
        }
    }

    private static func uniqueURL(for name: String, in directory: URL) -> URL {
        let candidate = directory.appending(path: name)
        guard FileManager.default.fileExists(atPath: candidate.path) else {
            return candidate
        }
        let base = candidate.deletingPathExtension().lastPathComponent
        let ext = candidate.pathExtension
        let suffix = (2...).lazy
            .map { directory.appending(path: ext.isEmpty ? "\(base) \($0)" : "\(base) \($0).\(ext)") }
            .first { !FileManager.default.fileExists(atPath: $0.path) }
        return suffix ?? candidate
    }
}
