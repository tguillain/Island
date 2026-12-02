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

    @Test func stripsEditionsInParenthesesOrBrackets() {
        #expect(CatalogArtworkQuery.baseTitle(of: "Honeycomb (Deluxe Edition)") == "Honeycomb")
        #expect(CatalogArtworkQuery.baseTitle(of: "Abbey Road [2019 Mix] (Remastered)") == "Abbey Road")
        #expect(CatalogArtworkQuery.baseTitle(of: "(What's the Story) Morning Glory?") == "(What's the Story) Morning Glory?")
        #expect(CatalogArtworkQuery.baseTitle(of: "(Untitled)") == "(Untitled)")
    }

    @Test func searchesTheSongFirstThenTheAlbum() throws {
        let searches = CatalogArtworkQuery.searches(artist: "Jitwam", title: "I'm a Rock", album: "Honeycomb (Deluxe Edition)", country: "FR")
        let items = searches.map { URLComponents(url: $0.url, resolvingAgainstBaseURL: false)?.queryItems ?? [] }

        #expect(searches.map(\.acceptsAnyResult) == [false, true])
        #expect(items[0].contains(URLQueryItem(name: "term", value: "Jitwam I'm a Rock")))
        #expect(items[0].contains(URLQueryItem(name: "entity", value: "song")))
        #expect(items[1].contains(URLQueryItem(name: "term", value: "Jitwam Honeycomb")))
        #expect(items[1].contains(URLQueryItem(name: "entity", value: "album")))
        #expect(items[1].contains(URLQueryItem(name: "country", value: "FR")))
    }

    @Test func songSearchesOnlyAcceptTheTracksAlbum() {
        let results = [Self.album("I'm a Rock - Single", id: 1), Self.album("Honeycomb (Deluxe Edition)", id: 2)]

        let deluxe = CatalogArtworkQuery.artworkURL(in: results, album: "Honeycomb (Deluxe Edition)", pixelSize: 300, acceptsAnyResult: false)
        let unrelated = CatalogArtworkQuery.artworkURL(in: [Self.album("Other", id: 3)], album: "Honeycomb", pixelSize: 300, acceptsAnyResult: false)

        #expect(deluxe?.absoluteString.contains("/2/") == true)
        #expect(unrelated == nil)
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

    @Test func opensTheSongPageInMusic() {
        let song = CatalogAlbum(
            collectionName: "Honeycomb (Deluxe Edition)",
            artworkUrl100: nil,
            trackViewUrl: URL(string: "https://music.apple.com/fr/album/im-a-rock/1779800061?i=1779800066&uo=4"),
            collectionViewUrl: URL(string: "https://music.apple.com/fr/album/honeycomb/1779800061?uo=4")
        )
        let album = CatalogAlbum(
            collectionName: "Honeycomb",
            artworkUrl100: nil,
            collectionViewUrl: URL(string: "https://music.apple.com/fr/album/honeycomb/1452887644?uo=4")
        )

        #expect(CatalogArtworkQuery.musicAppURL(for: song)?.absoluteString == "music://music.apple.com/fr/album/im-a-rock/1779800061?i=1779800066")
        #expect(CatalogArtworkQuery.musicAppURL(for: album)?.absoluteString == "music://music.apple.com/fr/album/honeycomb/1452887644")
    }

    @Test func returnsNilWithoutResults() {
        #expect(CatalogArtworkQuery.artworkURL(in: [], album: "Night lines", pixelSize: 300) == nil)
    }
}
