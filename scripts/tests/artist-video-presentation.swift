import Foundation

@main struct ArtistVideoPresentationChecks {
    static var assertions = 0
    static func check(_ value: @autoclosure () -> Bool, _ message: String) {
        precondition(value(), message); assertions += 1
    }
    static func track(url: String? = nil, spotify: String? = nil, preview: String? = "https://media.example/preview.m4a") -> Track {
        Track(trackId: 17, artistId: 4, spotifyArtistID: "artist", spotifyTrackID: spotify,
            artistName: "Artist", trackName: "Work", collectionName: "Collection", artworkUrl100: "https://media.example/cover.jpg",
            previewUrl: preview, externalURL: url, wrapperType: "track", releaseDate: "2026-11-04")
    }
    static func main() {
        var state = ArtistVideoCatalogPresentation()
        state.enter(artistPageID: "artist-a")
        check(state.artistPageID == "artist-a" && state.visibleCount == 6 && state.search.isEmpty, "Fresh context defaults")
        state.search = "live"; state.formatRawValue = "shorts"; state.category = "performance"
        state.visibleCount = 18; state.unavailableVideoTitle = "Removed work"
        let retained = state
        state.enter(artistPageID: "artist-a")
        check(state == retained, "Same stable artist retains filters/window/notice; display-name changes are irrelevant")
        let paneRoundTrip = state
        check(paneRoundTrip == retained, "A supplied retained value can be handed back to a remounted video pane")
        state.resetFilters()
        check(state.search.isEmpty && state.formatRawValue == "all" && state.category.isEmpty && state.visibleCount == 6, "Reset clears every filter and window")
        check(state.artistPageID == "artist-a" && state.unavailableVideoTitle == "Removed work", "Reset does not fabricate a new context or dismiss a source warning")
        state = retained; state.enter(artistPageID: "artist-b")
        check(state.artistPageID == "artist-b" && state.search.isEmpty && state.visibleCount == 6 && state.unavailableVideoTitle == nil, "Different artist resets presentation")
        state.enter(artistPageID: "artist-a")
        check(state.search.isEmpty && state.category.isEmpty && state.formatRawValue == "all", "A-B-A does not resurrect retired drafts")

        let spotify = "0123456789ABCDEFGHIJKL"
        check(spotify.count == 22, "Fixture is a canonical length")
        let exact = track(url: "https://music.example/track/17", spotify: spotify)
        check(ArtistCatalogFocusSource.originalURL(exact)?.absoluteString == "https://music.example/track/17", "Valid exact external destination wins")
        check(ArtistCatalogFocusSource.originalURL(track(spotify: spotify))?.absoluteString == "https://open.spotify.com/track/" + spotify, "Validated Spotify track fallback")
        check(ArtistCatalogFocusSource.originalURL(track(url: " \nhttps://music.example/track/17\t"))?.absoluteString == "https://music.example/track/17", "Surrounding provider whitespace is normalized, as on Android")
        check(ArtistCatalogFocusSource.originalURL(track(spotify: " \n" + spotify + "\t"))?.absoluteString == "https://open.spotify.com/track/" + spotify, "Surrounding track identity whitespace is normalized, as on Android")
        for invalid in [nil, "", "short", String(repeating: "A", count: 21), String(repeating: "A", count: 23), "0123456789ABCDEFGHIJK/", "0123456789ABCDEFGHIJKé"] as [String?] {
            check(ArtistCatalogFocusSource.originalURL(track(spotify: invalid)) == nil, "Invalid ID cannot become a track, artist or search URL")
        }
        for invalid in ["http://music.example/track/17", "javascript:alert(1)", "https://user:secret@music.example/17", "https://user@music.example/17", "https://", "file:///tmp/work"] {
            check(ArtistCatalogFocusSource.originalURL(track(url: invalid)) == nil, "Reject unsafe or non-HTTPS provider destination")
        }
        check(ArtistCatalogFocusSource.originalURL(track(url: "https://user@music.example/17", spotify: spotify))?.host == "open.spotify.com", "Invalid external URL may fall back only to a valid track identity")
        let displayed = ArtistCatalogFocusSource.presentation(track(spotify: spotify))
        check(displayed.trackId == 17 && displayed.artistId == 4 && displayed.spotifyTrackID == spotify, "Display copy keeps provider identity")
        check(displayed.trackName == "Work" && displayed.artistName == "Artist" && displayed.collectionName == "Collection", "Display copy keeps factual credits")
        check(displayed.previewUrl == "https://media.example/preview.m4a" && displayed.artworkUrl100 == "https://media.example/cover.jpg", "Display copy preserves actual preview/artwork sources")
        check(displayed.externalURL == "https://open.spotify.com/track/" + spotify, "Only the validated displayed destination is normalized")
        check(track(spotify: spotify).externalURL == nil, "Original callback source remains unchanged")
        print("Artist video presentation and focus source: \(assertions) assertions passed. Pure production values only; not native pane/navigation or playback acceptance.")
    }
}
