import Foundation

struct CatalogArtworkLoader: Sendable {
    private static let pixelSize = 300

    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func artworkData(artist: String, title: String, album: String) async -> Data? {
        let searches = CatalogArtworkQuery.searches(artist: artist, title: title, album: album, country: Locale.current.region?.identifier)
        for search in searches {
            guard !Task.isCancelled else {
                return nil
            }
            if let data = await artworkData(for: search, album: album) {
                return data
            }
        }
        return nil
    }

    private func artworkData(for search: CatalogSearch, album: String) async -> Data? {
        guard
            let (searchData, _) = try? await session.data(from: search.url),
            let response = try? JSONDecoder().decode(CatalogSearchResponse.self, from: searchData),
            let imageURL = CatalogArtworkQuery.artworkURL(
                in: response.results,
                album: album,
                pixelSize: Self.pixelSize,
                acceptsAnyResult: search.acceptsAnyResult
            ),
            let (imageData, _) = try? await session.data(from: imageURL)
        else {
            return nil
        }
        return imageData
    }
}
