package com.nash.skyos.data

import com.nash.skyos.model.music.MusicCatalogSource
import com.skydown.shared.model.Track
import com.nash.skyos.ui.model.canonicalZweizweiArtistName
import com.nash.skyos.ui.model.defaultZweizweiMusicArtists
import kotlinx.coroutines.flow.map

/** Existing artist/Spotify sources behind the music owner's injectable boundary. */
class AppMusicCatalogSource : MusicCatalogSource {
    override val artistNames = ArtistPagesStore.pages.map { pages ->
        pages.filter { it.brand == ArtistPageBrand.Zweizwei }.map { it.artistName }
    }
    override val spotifyConnected = SpotifyAuthManager.isConnected

    override fun artistOptions(names: List<String>): List<String> =
        ArtistPageCatalog.options(catalogPages(), defaultZweizweiMusicArtists)

    override fun displayArtistName(artist: String): String =
        ArtistPageCatalog.resolve(catalogPages(), artist)?.artistName ?: artist

    override suspend fun fetchTracks(artist: String): Result<List<Track>> {
        val lookup = ArtistPageCatalog.providerLookup(catalogPages(), artist).getOrElse { return Result.failure(it) }
        return AppContainer.musicService.fetchTracks(canonicalZweizweiArtistName(lookup))
    }

    private fun catalogPages() = ArtistPagesStore.pages.value.filter {
        it.brand == ArtistPageBrand.Zweizwei || it.slug == "nicma-nicma-music"
    }

    override fun disconnectSpotify() = SpotifyAuthManager.disconnect()
    override fun clearSpotifyError() = SpotifyAuthManager.clearError()
}
