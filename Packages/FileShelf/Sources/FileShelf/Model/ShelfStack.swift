import Foundation
import UniformTypeIdentifiers

public struct ShelfFile: Identifiable, Codable, Sendable, Equatable {
    public let id: UUID
    public let url: URL

    public var name: String {
        url.lastPathComponent
    }

    var normalizedPath: String {
        url.standardizedFileURL.path
    }
}

public struct ShelfStack: Identifiable, Codable, Sendable, Equatable {
    public let id: UUID
    public internal(set) var files: [ShelfFile]
    public let addedAt: Date

    public var urls: [URL] {
        files.map(\.url)
    }

    public var title: String {
        guard files.count != 1 else {
            return files[0].name
        }
        return "\(files.count) \(kindNoun)"
    }

    private var kindNoun: String {
        let types = files.map { UTType(filenameExtension: $0.url.pathExtension) }
        if types.allSatisfy({ $0?.conforms(to: .image) == true }) {
            return "images"
        }
        if types.allSatisfy({ $0?.conforms(to: .pdf) == true }) {
            return "PDFs"
        }
        if types.allSatisfy({ $0?.conforms(to: .movie) == true }) {
            return "videos"
        }
        return "files"
    }
}
