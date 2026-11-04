package com.nash.skyos.ui.model

import com.skydown.shared.model.Track
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertSame
import org.junit.Test

class ArtistCatalogTrackSourceTest {
    private fun track(id: Int = 1, preview: String? = "https://example.test/preview.mp3",
        external: String? = "https://example.test/original") = Track(
        trackId = id, artistId = 22, artistName = "Artist", trackName = "Work $id",
        previewUrl = preview, externalUrl = external)

    @Test fun focusUsesCurrentLoadedMetadataNotCachedPlaybackObject() {
        val cached = track().copy(collectionName = "Old")
        val current = cached.copy(collectionName = "Current")
        val playback = MusicPreviewSessionState(cached, MusicPreviewIdentity.of(cached), "Artist", MusicPreviewPhase.Paused)
        assertSame(current, ArtistCatalogTrackSource.focused(listOf(current), true, playback))
    }

    @Test fun removedCachedSongCannotBecomeFocusThroughArtistScopeAlone() {
        val removed = track()
        val current = track(2)
        val playback = MusicPreviewSessionState(removed, MusicPreviewIdentity.of(removed), "Artist", MusicPreviewPhase.Playing)
        assertSame(current, ArtistCatalogTrackSource.focused(listOf(current), true, playback))
        assertNull(ArtistCatalogTrackSource.focused(emptyList(), true, playback))
    }

    @Test fun loadingOrFailureSuppressesFocusAndLateActions() {
        val song = track()
        assertNull(ArtistCatalogTrackSource.focused(listOf(song), false, MusicPreviewSessionState()))
        assertNull(ArtistCatalogTrackSource.current(song, listOf(song), false))
    }

    @Test fun changedRemovedOrDuplicateActualSourcesRejectTheOldTap() {
        val song = track()
        assertNull(ArtistCatalogTrackSource.current(song, listOf(song.copy(previewUrl = "https://example.test/new.mp3")), true))
        assertNull(ArtistCatalogTrackSource.current(song, emptyList(), true))
        assertNull(ArtistCatalogTrackSource.current(song, listOf(song, song), true))
        assertSame(song, ArtistCatalogTrackSource.current(song, listOf(song), true))
    }

    @Test fun changedOriginalDoesNotOpenThroughAnUnchangedPreviewIdentity() {
        val song = track()
        val changed = song.copy(externalUrl = "https://example.test/new-original")
        assertNull(ArtistCatalogTrackSource.current(song, listOf(changed), true))
    }

    @Test fun actualHttpsOriginalHasPriorityAndCredentialsAreRejected() {
        val song = track(preview = null)
        assertEquals(song.externalUrl, ArtistCatalogTrackSource.originalURL(song))
        assertEquals(song.externalUrl, ArtistCatalogTrackSource.originalURL(song.copy(externalUrl = " \n${song.externalUrl}\t")))
        assertNull(ArtistCatalogTrackSource.originalURL(song.copy(externalUrl = "https://name:password@example.test/work")))
        assertNull(ArtistCatalogTrackSource.originalURL(song.copy(externalUrl = "http://example.test/work")))
        assertNull(ArtistCatalogTrackSource.originalURL(song.copy(externalUrl = "javascript:alert(1)")))
    }

    @Test fun validSpotifyTrackIdProvidesOnlyATrackDestination() {
        val id = "73HRKI6lyEEdBUFpHybBi9"
        val song = track(preview = null, external = null).copy(spotifyTrackId = id)
        assertEquals("https://open.spotify.com/track/$id", ArtistCatalogTrackSource.originalURL(song))
        assertEquals("https://open.spotify.com/track/$id", ArtistCatalogTrackSource.originalURL(song.copy(spotifyTrackId = " \n$id\t")))
        assertEquals(ArtistCatalogTrackSource.originalURL(song), ArtistCatalogTrackSource.presentation(song).externalUrl)
        assertNull(ArtistCatalogTrackSource.originalURL(song.copy(spotifyTrackId = "https://evil.test/path")))
    }

    @Test fun artistIdIsNotMislabeledAsTheOriginalSong() {
        val song = track(preview = null, external = null).copy(spotifyArtistId = "4sFriYUii2u4qQo6KWVnMj")
        assertNull(ArtistCatalogTrackSource.originalURL(song))
    }

    @Test fun displayFallbackIsNotPromotedIntoActualSourceIdentity() {
        val raw = track(preview = null, external = null).copy(spotifyTrackId = "73HRKI6lyEEdBUFpHybBi9")
        val display = ArtistCatalogTrackSource.presentation(raw)
        assertNull(ArtistCatalogTrackSource.current(display, listOf(raw), true))
        assertSame(raw, ArtistCatalogTrackSource.current(raw, listOf(raw), true))
    }
}
