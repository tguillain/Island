import Foundation

struct CatalogAlbum: Decodable, Sendable, Equatable {
    let collectionName: String
    let artworkUrl100: URL?
}

struct CatalogSearchResponse: Decodable, Sendable {
    let results: [CatalogAlbum]
}

enum CatalogArtworkQuery {
    private static let releaseSuffixes = [" - Single", " - EP"]
    private static let thumbnailToken = "100x100bb"

    static func searchURL(artist: String, album: String, country: String?) -> URL? {
        var components = URLComponents(string: "https://itunes.apple.com/search")
        var queryItems = [
            URLQueryItem(name: "term", value: "\(artist) \(baseTitle(of: album))"),
            URLQueryItem(name: "entity", value: "album"),
            URLQueryItem(name: "limit", value: "10"),
        ]
        if let country {
            queryItems.append(URLQueryItem(name: "country", value: country))
        }
        components?.queryItems = queryItems
        return components?.url
    }

    static func baseTitle(of album: String) -> String {
        guard let suffix = releaseSuffixes.first(where: album.hasSuffix) else {
            return album
        }
        return String(album.dropLast(suffix.count))
    }

    static func artworkURL(in results: [CatalogAlbum], album: String, pixelSize: Int) -> URL? {
        let exactMatch = results.first { $0.collectionName.caseInsensitiveCompare(album) == .orderedSame }
        let looseMatch = results.first { $0.collectionName.localizedCaseInsensitiveContains(baseTitle(of: album)) }
        guard let thumbnail = (exactMatch ?? looseMatch ?? results.first)?.artworkUrl100 else {
            return nil
        }
        let resized = thumbnail.absoluteString.replacingOccurrences(of: thumbnailToken, with: "\(pixelSize)x\(pixelSize)bb")
        return URL(string: resized)
    }
}
