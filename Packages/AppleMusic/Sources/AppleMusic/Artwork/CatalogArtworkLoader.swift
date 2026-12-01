import Foundation

struct CatalogArtworkLoader: Sendable {
    private static let pixelSize = 300

    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func artworkData(artist: String, album: String) async -> Data? {
        guard
            let searchURL = CatalogArtworkQuery.searchURL(artist: artist, album: album, country: Locale.current.region?.identifier),
            let (searchData, _) = try? await session.data(from: searchURL),
            let response = try? JSONDecoder().decode(CatalogSearchResponse.self, from: searchData),
            let imageURL = CatalogArtworkQuery.artworkURL(in: response.results, album: album, pixelSize: Self.pixelSize),
            let (imageData, _) = try? await session.data(from: imageURL)
        else {
            return nil
        }
        return imageData
    }
}
