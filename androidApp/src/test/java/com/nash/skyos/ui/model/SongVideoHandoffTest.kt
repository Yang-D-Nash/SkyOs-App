package com.nash.skyos.ui.model

import com.skydown.shared.model.Track
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/** Fresh loaded metadata only. No native player, preview transport, URL parser from Android or server calls. */
class SongVideoHandoffTest {
    private val track = Track(7, 8, spotifyArtistId = "artist", spotifyTrackId = "track", artistName = "Artist",
        trackName = "Original Song", previewUrl = "https://example.test/audio.mp3", externalUrl = "https://example.test/original")
    private val video = clip("clip", "Original Song")

    @Test fun providerAndPreviewTapsRequireOneExactCurrentLoadedSource() {
        val refreshed = track.copy(trackName = "Updated title", artistName = "Updated display name")
        assertEquals(refreshed, SongVideoHandoff.currentTrack(track, listOf(refreshed)))
        assertNull(SongVideoHandoff.currentTrack(track, emptyList()))
        assertNull(SongVideoHandoff.currentTrack(track, listOf(track, track)))
        for (changed in listOf(track.copy(previewUrl = "https://example.test/new.mp3"),
            track.copy(spotifyTrackId = "other"), track.copy(spotifyArtistId = "other"),
            track.copy(artistId = 99), track.copy(trackId = 99))) {
            assertNull(SongVideoHandoff.currentTrack(track, listOf(changed)))
        }
        val external = track.copy(previewUrl = null)
        assertNull(SongVideoHandoff.currentTrack(external,
            listOf(external.copy(externalUrl = "https://example.test/changed-original"))))
        assertEquals(track.copy(externalUrl = "https://example.test/new-provider-page"),
            SongVideoHandoff.currentTrack(track, listOf(track.copy(externalUrl = "https://example.test/new-provider-page"))))
    }

    @Test fun currentRelatedWorkResolvesTheFreshClipButDoesNotTouchCallerSelectionOrPlayback() {
        val fresh = video.copy(title = "Updated video metadata")
        assertEquals(fresh, SongVideoHandoff.resolve(video, track, listOf(track), listOf(fresh)))
        var pauses = 0
        var selected = fresh
        SongVideoHandoff.resolve(video, track, emptyList(), listOf(fresh))?.let { pauses++; selected = it }
        assertEquals(0, pauses)
        assertEquals(fresh, selected)
    }

    @Test fun removedOrDuplicateSourceSongNeverFallsBackToAnotherLoadedTrack() {
        assertNull(SongVideoHandoff.resolve(video, track, emptyList(), listOf(video)))
        assertNull(SongVideoHandoff.resolve(video, track, listOf(track, track.copy(trackName = "Different metadata")), listOf(video)))
        assertNull(SongVideoHandoff.resolve(video, track, listOf(track.copy(trackId = 99)), listOf(video)))
    }

    @Test fun changedProviderArtistOrExactAudioSourceRejectsTheCapturedOldSong() {
        for (changed in listOf(track.copy(previewUrl = "https://example.test/new.mp3"), track.copy(artistId = 99),
            track.copy(spotifyTrackId = "new-track"), track.copy(spotifyArtistId = "other-artist"))) {
            assertNull(SongVideoHandoff.resolve(video, track, listOf(changed), listOf(video)))
        }
        val external = track.copy(previewUrl = null)
        assertNull(SongVideoHandoff.resolve(video, external, listOf(external.copy(externalUrl = "https://example.test/other")), listOf(video)))
        assertEquals(video, SongVideoHandoff.resolve(video, track, listOf(track.copy(externalUrl = "https://example.test/new-page")), listOf(video)))
    }

    @Test fun freshSongTitleAndArtistMetadataAreUsedWithoutReinterpretingSourceIdentity() {
        val freshTrack = track.copy(trackName = "New Song", artistName = "New display name")
        val freshVideo = video.copy(catalogSongTitle = "New Song", title = "Fresh clip")
        assertEquals(freshVideo, SongVideoHandoff.resolve(video, track, listOf(freshTrack), listOf(freshVideo)))
        assertNull(SongVideoHandoff.resolve(video, track, listOf(freshTrack), listOf(video)))
    }

    @Test fun removedPrivateDuplicateOrSourceChangedClipsDoNotReplaceTheUserSelection() {
        assertNull(SongVideoHandoff.resolve(video, track, listOf(track), emptyList()))
        assertNull(SongVideoHandoff.resolve(video, track, listOf(track), listOf(video.copy(isPublic = false))))
        assertNull(SongVideoHandoff.resolve(video, track, listOf(track), listOf(video, video)))
        assertNull(SongVideoHandoff.resolve(video, track, listOf(track), listOf(video.copy(externalUrl = "https://www.youtube.com/watch?v=other"))))
    }

    @Test fun releaseKeysPreserveWordBoundariesAndUseOnlyAnExactFreshTitle() {
        val accented = track.copy(trackName = "Café Light")
        assertEquals(listOf(clip("match", "CAFE-LIGHT")), SongVideoHandoff.relatedVideos(accented,
            listOf(clip("match", "CAFE-LIGHT"), clip("different", "CafeLight"))))
        assertEquals(listOf(video.copy(catalogSongTitle = "", title = "Original Song")),
            SongVideoHandoff.relatedVideos(track, listOf(video.copy(catalogSongTitle = "", title = "Original Song"))))
        assertTrue(SongVideoHandoff.relatedVideos(track.copy(trackName = "---"), listOf(video)).isEmpty())
    }

    private fun clip(id: String, song: String) = VideoHubItem(id, "Video", "", "", "", "", "", "", "", "", "",
        true, false, externalUrl = "https://www.youtube.com/watch?v=abcdefghijk", createdAtMillis = 1, catalogSongTitle = song)
}
