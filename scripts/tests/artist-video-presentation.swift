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
        state.selection.select(id: "clip", url: "https://youtu.be/AAAAAAAAAAA")
        var versions = MusicRelatedVideoWindow(); versions.toggle(total: 9, selectedIndex: 7)
        state.relatedWindows["song:work"] = versions
        let retained = state
        state.enter(artistPageID: "artist-a")
        check(state == retained, "Same stable artist retains filters/window/notice; display-name changes are irrelevant")
        let paneRoundTrip = state
        check(paneRoundTrip == retained, "A supplied retained value can be handed back to a remounted video pane")
        state.resetFilters()
        check(state.search.isEmpty && state.formatRawValue == "all" && state.category.isEmpty && state.visibleCount == 6, "Reset clears every filter and window")
        check(state.artistPageID == "artist-a" && state.unavailableVideoTitle == "Removed work", "Reset does not fabricate a new context or dismiss a source warning")
        check(state.selection == retained.selection, "Resetting filters does not erase the selected video")
        check(state.relatedWindows == retained.relatedWindows, "Filter reset and retained pane value keep disclosure/page state")
        state = retained; state.enter(artistPageID: "artist-b")
        check(state.artistPageID == "artist-b" && state.search.isEmpty && state.visibleCount == 6 && state.unavailableVideoTitle == nil, "Different artist resets presentation")
        state.enter(artistPageID: "artist-a")
        check(state.search.isEmpty && state.category.isEmpty && state.formatRawValue == "all", "A-B-A does not resurrect retired drafts")
        check(state.selection.id.isEmpty, "A different artist/session cannot inherit the old selection")
        check(state.relatedWindows.isEmpty, "A different artist/session cannot resurrect prior disclosure windows")
        selectionChecks()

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

    static func selectionChecks() {
        let url = "https://youtu.be/AAAAAAAAAAA"
        var focus = ArtistVideoSelection()
        check(!focus.matches(id: "", url: ""), "An empty focus selects nothing")
        focus.select(id: "clip", url: url)
        let selected = focus
        focus.select(id: "", url: url); focus.select(id: "other", url: "")
        check(focus == selected, "Incomplete selection cannot overwrite an existing choice")
        check(focus.matches(id: "clip", url: url), "Same source remains selected")
        check(!focus.matches(id: "clip", url: url + "&changed") && !focus.matches(id: "other", url: url), "Same title/partial identity does not select another source")
        focus.reconcile(sources: [], settled: false)
        check(focus == selected, "Loading/error/filtered emptiness does not revoke a known choice")
        focus.reconcile(sources: [("clip", url), ("other", "https://youtu.be/BBBBBBBBBBB")], settled: true)
        check(focus == selected, "Full settled catalog retains an exact selected source")
        focus.reconcile(sources: [("clip", url), ("clip", url)], settled: true)
        check(focus.id.isEmpty, "Ambiguous duplicate catalog identity clears focus")
        focus = selected; focus.reconcile(sources: [("clip", "https://youtu.be/BBBBBBBBBBB")], settled: true)
        check(focus.id.isEmpty, "Replaced source is not mislabeled selected")
        focus = selected; focus.reconcile(sources: [], settled: true)
        check(focus.id.isEmpty, "Removed source loses its selection without choosing a replacement")

        let checkpoint = YouTubePlaybackCheckpoint()
        let first = checkpoint.begin(videoID: "AAAAAAAAAAA", token: "first")!
        check(checkpoint.receive(.init(sequence: 1, state: .playing, seconds: 42.5, duration: 120), lease: first), "Actual playing sample records position")
        checkpoint.close(first)
        let reopened = checkpoint.begin(videoID: "AAAAAAAAAAA", token: "reopen")!
        check(reopened.startSeconds == 42.5 && selected.matches(id: "clip", url: url), "Return/reopen retains the public choice and provider position separately")
        check(!checkpoint.receive(.init(sequence: 2, state: .paused, seconds: 99, duration: 120), lease: first), "Late old close cannot overwrite the reopened checkpoint")
        check(checkpoint.receive(.init(sequence: 1, state: .ready, seconds: 0, duration: 120), lease: reopened), "A reopened player can acknowledge ready")
        check(checkpoint.savedPosition(videoID: "AAAAAAAAAAA") == 42.5, "Ready is not confirmed playback at zero")
        checkpoint.reset()
        check(!checkpoint.receive(.init(sequence: 2, state: .playing, seconds: 99, duration: 120), lease: reopened), "Old account samples cannot repopulate cleared history")
    }
}
