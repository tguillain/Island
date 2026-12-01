import Foundation

public struct ShelfItem: Identifiable, Codable, Sendable, Equatable {
    public let id: UUID
    public let url: URL
    public let addedAt: Date

    public var name: String {
        url.lastPathComponent
    }

    var normalizedPath: String {
        url.standardizedFileURL.path
    }
}
