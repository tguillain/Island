import Foundation

struct CatalogArtworkLoader: Sendable {
    private static let pixelSize = 300

    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func artworkData(artist: String, title: String, album: String) async -> Data? {
        for search in searches(artist: artist, title: title, album: album) {
            guard !Task.isCancelled else {
                return nil
            }
            guard
                let results = await results(for: search),
                let imageURL = CatalogArtworkQuery.artworkURL(
                    in: results,
                    album: album,
                    pixelSize: Self.pixelSize,
                    acceptsAnyResult: search.acceptsAnyResult
                ),
                let (imageData, _) = try? await session.data(from: imageURL)
            else {
                continue
            }
            return imageData
        }
        return nil
    }

    func musicAppURL(artist: String, title: String, album: String) async -> URL? {
        for search in searches(artist: artist, title: title, album: album) {
            guard
                let results = await results(for: search),
                let match = CatalogArtworkQuery.match(in: results, album: album, acceptsAnyResult: false),
                let url = CatalogArtworkQuery.musicAppURL(for: match)
            else {
                continue
            }
            return url
        }
        return nil
    }

    private func searches(artist: String, title: String, album: String) -> [CatalogSearch] {
        CatalogArtworkQuery.searches(artist: artist, title: title, album: album, country: Locale.current.region?.identifier)
    }

    private func results(for search: CatalogSearch) async -> [CatalogAlbum]? {
        guard
            let (data, _) = try? await session.data(from: search.url),
            let response = try? JSONDecoder().decode(CatalogSearchResponse.self, from: data)
        else {
            return nil
        }
        return response.results
    }
}
