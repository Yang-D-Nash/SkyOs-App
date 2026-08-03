package com.nash.skyos.ui.model

import com.nash.skyos.R
import com.nash.skyos.data.AppTextResolver
import com.skydown.shared.model.Track
import java.net.URLEncoder
import java.nio.charset.StandardCharsets

data class ArtistSocialProfile(
    val artist: String,
    val handle: String,
    val instagramUrl: String,
)

data class MusicInstagramDestination(
    val title: String,
    val subtitle: String,
    val instagramUrl: String,
)

data class MusicUiState(
    val selectedArtist: String = "Dangu",
    val availableArtists: List<String> = defaultZweizweiMusicArtists,
    val tracks: List<Track> = emptyList(),
    val isSpotifyConnected: Boolean = false,
    val isLoading: Boolean = false,
    val errorMessage: String? = null,
) {
    val selectedArtistSocialProfile: ArtistSocialProfile?
        get() = artistSocialProfiles[musicArtistKey(selectedArtist)]

    val instagramHubDestinations: List<MusicInstagramDestination>
        get() = buildList {
            addAll(
                availableArtists.map { artist ->
                    artistSocialProfiles[musicArtistKey(artist)]?.let { profile ->
                        MusicInstagramDestination(
                            title = profile.artist,
                            subtitle = AppTextResolver.string(
                                R.string.music_instagram_artist_subtitle,
                                profile.handle,
                            ),
                            instagramUrl = profile.instagramUrl,
                        )
                    } ?: MusicInstagramDestination(
                        title = artist,
                        subtitle = artist,
                        instagramUrl = instagramSearchUrlForArtist(artist),
                    )
                },
            )
        }
}

private val artistSocialProfiles = mapOf(
    musicArtistKey("Dangu") to ArtistSocialProfile(
        artist = "Dangu",
        handle = "@danguofficial",
        instagramUrl = "https://www.instagram.com/danguofficial/",
    ),
)

private fun instagramSearchUrlForArtist(artist: String): String {
    val encoded = URLEncoder.encode(artist, StandardCharsets.UTF_8.name())
    return "https://www.instagram.com/explore/search/keyword/?q=$encoded"
}
