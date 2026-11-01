package com.nash.skyos.model.music

import com.skydown.shared.model.Track
import kotlinx.coroutines.flow.Flow

/** Inputs to the music state owner; adapters retain provider and platform IO. */
interface MusicCatalogSource {
    val artistNames: Flow<List<String>>
    val spotifyConnected: Flow<Boolean>
    suspend fun fetchTracks(artist: String): Result<List<Track>>
    fun disconnectSpotify()
    fun clearSpotifyError()
}
