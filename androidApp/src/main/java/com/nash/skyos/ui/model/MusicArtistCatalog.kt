package com.nash.skyos.ui.model

import java.util.Locale

val defaultZweizweiMusicArtists = listOf(
    "Dangu",
)

private val canonicalSpotifyArtistIdsByKey = mapOf(
    musicArtistKey("Dangu") to "08rIanUNO6en6coKEafyPO",
    musicArtistKey("DANGU61") to "08rIanUNO6en6coKEafyPO",
)

fun canonicalSpotifyArtistUrlForMusicArtist(artist: String): String? {
    val artistId = canonicalSpotifyArtistIdsByKey[musicArtistKey(artist)] ?: return null
    return "https://open.spotify.com/artist/$artistId"
}

fun mergeZweizweiMusicArtists(@Suppress("UNUSED_PARAMETER") liveArtists: Iterable<String>): List<String> {
    return defaultZweizweiMusicArtists
}

fun musicArtistKey(artist: String): String {
    return artist
        .trim()
        .lowercase(Locale.ROOT)
        .replace(Regex("[^a-z0-9]+"), "")
}
