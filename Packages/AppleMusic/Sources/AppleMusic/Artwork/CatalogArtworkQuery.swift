import Foundation

struct CatalogAlbum: Decodable, Sendable, Equatable {
    let collectionName: String
    let artworkUrl100: URL?
}

struct CatalogSearchResponse: Decodable, Sendable {
    let results: [CatalogAlbum]
}

struct CatalogSearch: Sendable, Equatable {
    let url: URL
    let acceptsAnyResult: Bool
}

enum CatalogArtworkQuery {
    private static let releaseSuffixes = [" - Single", " - EP"]
    private static let trailingEditionPattern = #"\s*[\(\[][^\(\)\[\]]*[\)\]]\s*$"#
    private static let thumbnailToken = "100x100bb"

    static func searches(artist: String, title: String, album: String, country: String?) -> [CatalogSearch] {
        [
            searchURL(term: "\(artist) \(title)", entity: "song", country: country)
                .map { CatalogSearch(url: $0, acceptsAnyResult: false) },
            searchURL(term: "\(artist) \(baseTitle(of: album))", entity: "album", country: country)
                .map { CatalogSearch(url: $0, acceptsAnyResult: true) },
        ].compactMap { $0 }
    }

    static func baseTitle(of album: String) -> String {
        var title = album
        if let suffix = releaseSuffixes.first(where: title.hasSuffix) {
            title = String(title.dropLast(suffix.count))
        }
        while let range = title.range(of: trailingEditionPattern, options: .regularExpression), range.lowerBound != title.startIndex {
            title.removeSubrange(range)
        }
        return title
    }

    static func artworkURL(in results: [CatalogAlbum], album: String, pixelSize: Int, acceptsAnyResult: Bool = true) -> URL? {
        let base = baseTitle(of: album)
        let exactMatch = results.first { $0.collectionName.caseInsensitiveCompare(album) == .orderedSame }
        let looseMatch = results.first { result in
            baseTitle(of: result.collectionName).caseInsensitiveCompare(base) == .orderedSame
                || result.collectionName.localizedCaseInsensitiveContains(base)
        }
        let fallback = acceptsAnyResult ? results.first : nil
        guard let thumbnail = (exactMatch ?? looseMatch ?? fallback)?.artworkUrl100 else {
            return nil
        }
        let resized = thumbnail.absoluteString.replacingOccurrences(of: thumbnailToken, with: "\(pixelSize)x\(pixelSize)bb")
        return URL(string: resized)
    }

    private static func searchURL(term: String, entity: String, country: String?) -> URL? {
        var components = URLComponents(string: "https://itunes.apple.com/search")
        var queryItems = [
            URLQueryItem(name: "term", value: term),
            URLQueryItem(name: "entity", value: entity),
            URLQueryItem(name: "limit", value: "10"),
        ]
        if let country {
            queryItems.append(URLQueryItem(name: "country", value: country))
        }
        components?.queryItems = queryItems
        return components?.url
    }
}
