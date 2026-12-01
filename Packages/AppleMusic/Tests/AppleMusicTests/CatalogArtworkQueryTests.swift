import Foundation
import Testing
@testable import AppleMusic

struct CatalogArtworkQueryTests {
    private static func album(_ name: String, id: Int) -> CatalogAlbum {
        CatalogAlbum(
            collectionName: name,
            artworkUrl100: URL(string: "https://is1-ssl.mzstatic.com/image/thumb/\(id)/100x100bb.jpg")
        )
    }

    @Test func stripsSingleAndEPSuffixes() {
        #expect(CatalogArtworkQuery.baseTitle(of: "Heaven / Hell - Single") == "Heaven / Hell")
        #expect(CatalogArtworkQuery.baseTitle(of: "Night lines - EP") == "Night lines")
        #expect(CatalogArtworkQuery.baseTitle(of: "Night lines") == "Night lines")
    }

    @Test func searchURLUsesArtistAlbumAndCountry() throws {
        let url = try #require(CatalogArtworkQuery.searchURL(artist: "Neon coast", album: "Heaven / Hell - Single", country: "FR"))
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []

        #expect(items.contains(URLQueryItem(name: "term", value: "Neon coast Heaven / Hell")))
        #expect(items.contains(URLQueryItem(name: "entity", value: "album")))
        #expect(items.contains(URLQueryItem(name: "country", value: "FR")))
    }

    @Test func prefersExactAlbumMatchAndResizesArtwork() {
        let results = [Self.album("Heaven", id: 1), Self.album("Heaven / Hell - Single", id: 2)]

        let url = CatalogArtworkQuery.artworkURL(in: results, album: "Heaven / Hell - Single", pixelSize: 300)

        #expect(url?.absoluteString == "https://is1-ssl.mzstatic.com/image/thumb/2/300x300bb.jpg")
    }

    @Test func fallsBackToLooseThenFirstMatch() {
        let loose = CatalogArtworkQuery.artworkURL(in: [Self.album("Other", id: 1), Self.album("Night lines (Deluxe)", id: 2)], album: "Night lines - EP", pixelSize: 300)
        let first = CatalogArtworkQuery.artworkURL(in: [Self.album("Other", id: 1)], album: "Night lines", pixelSize: 300)

        #expect(loose?.absoluteString.contains("/2/") == true)
        #expect(first?.absoluteString.contains("/1/") == true)
    }

    @Test func returnsNilWithoutResults() {
        #expect(CatalogArtworkQuery.artworkURL(in: [], album: "Night lines", pixelSize: 300) == nil)
    }
}
