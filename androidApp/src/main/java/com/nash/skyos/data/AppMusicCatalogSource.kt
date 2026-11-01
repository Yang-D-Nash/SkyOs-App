package com.nash.skyos.data

import com.nash.skyos.model.music.MusicCatalogSource
import com.skydown.shared.model.Track
import kotlinx.coroutines.flow.map

/** Existing artist/Spotify sources behind the music owner's injectable boundary. */
class AppMusicCatalogSource : MusicCatalogSource {
    override val artistNames = ArtistPagesStore.pages.map { pages ->
        pages.filter { it.brand == ArtistPageBrand.Zweizwei }.map { it.artistName }
    }
    override val spotifyConnected = SpotifyAuthManager.isConnected

    override suspend fun fetchTracks(artist: String): Result<List<Track>> =
        AppContainer.musicService.fetchTracks(artist)

    override fun disconnectSpotify() = SpotifyAuthManager.disconnect()
    override fun clearSpotifyError() = SpotifyAuthManager.clearError()
}
