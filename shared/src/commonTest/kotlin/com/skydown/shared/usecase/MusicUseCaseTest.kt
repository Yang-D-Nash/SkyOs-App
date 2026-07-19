package com.skydown.shared.usecase

import com.skydown.shared.model.Track
import kotlin.test.Test
import kotlin.test.assertEquals

class MusicUseCaseTest {
    @Test
    fun mave040DoesNotIncludeMaveTracks() {
        val mave040 = track(
            artistName = "MAVE040",
            spotifyArtistId = "063fLJsBxNLbnInxl0BnDg",
        )
        val mave = track(
            artistName = "MAVE",
            spotifyArtistId = null,
        )

        assertEquals(listOf(mave040), MusicUseCase.filterArtistTracks("MAVE040", listOf(mave040, mave)))
    }

    @Test
    fun danguDisplayNameMatchesLegacySpotifyArtistName() {
        val dangu = track(
            artistName = "DANGU61",
            spotifyArtistId = null,
        )

        assertEquals(listOf(dangu), MusicUseCase.filterArtistTracks("Dangu", listOf(dangu)))
    }

    private fun track(artistName: String, spotifyArtistId: String?): Track = Track(
        trackId = 1,
        artistId = 1,
        spotifyArtistId = spotifyArtistId,
        spotifyTrackId = null,
        artistName = artistName,
        trackName = "Test Track",
        collectionName = null,
        artworkUrl100 = null,
        previewUrl = null,
        externalUrl = null,
        wrapperType = "track",
        releaseDate = null,
    )
}
