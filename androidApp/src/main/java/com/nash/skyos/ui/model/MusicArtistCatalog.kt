package com.nash.skyos.ui.model

import java.util.Locale
import com.nash.skyos.data.ArtistPageBrand
import com.nash.skyos.data.ArtistPageUi
import com.nash.skyos.data.ArtistPageCatalog

val defaultZweizweiMusicArtists = listOf(
    "JANNO",
    "MAVE040",
    "Tangajoe007",
    "Dangu",
    "Yang D. Nash",
    "ThaDude",
    "Adnan",
    "J3r-ry",
    "NICMA MUSIC",
)

private val canonicalSpotifyArtistIdsByKey = mapOf(
    musicArtistKey("JANNO") to "7hpiHzP9aLLb5liDLxtwhM",
    musicArtistKey("MAVE040") to "063fLJsBxNLbnInxl0BnDg",
    musicArtistKey("Tangajoe007") to "0OA5dgpVdwzI8K82m8FPxN",
    musicArtistKey("Dangu") to "08rIanUNO6en6coKEafyPO",
    musicArtistKey("DANGU61") to "08rIanUNO6en6coKEafyPO",
    musicArtistKey("Yang D. Nash") to "63Sh0kQAWW3ZWn2aKDksbo",
    musicArtistKey("ThaDude") to "0Jmb7DXFkKxxRjqD70vi0e",
    musicArtistKey("Adnan") to "4sFriYUii2u4qQo6KWVnMj",
    musicArtistKey("J3r-ry") to "1i8NrvRczqOFEdQu9il9iO",
    musicArtistKey("NICMA MUSIC") to "0OoRIo7pJjtLgg3qyf1oDS",
    musicArtistKey("NICMA") to "0OoRIo7pJjtLgg3qyf1oDS",
)

fun canonicalSpotifyArtistUrlForMusicArtist(artist: String): String? {
    val artistId = canonicalSpotifyArtistIdsByKey[musicArtistKey(artist)] ?: return null
    return "https://open.spotify.com/artist/$artistId"
}

/** Presentation routing only; reuses the existing Nicma artist page and permissions. */
fun musicCatalogArtistPageBrand(artist: String, pages: List<ArtistPageUi> = emptyList()): ArtistPageBrand =
    ArtistPageCatalog.resolve(pages, artist)?.brand
        ?: if (musicArtistKey(artist) in setOf("nicma", "nicmamusic")) ArtistPageBrand.Nicma else ArtistPageBrand.Zweizwei

fun mergeZweizweiMusicArtists(liveArtists: Iterable<String>): List<String> {
    val merged = linkedMapOf<String, String>()

    defaultZweizweiMusicArtists.forEach { fallbackArtist ->
        val canonicalArtist = canonicalZweizweiArtistName(fallbackArtist)
        val key = musicArtistKey(canonicalArtist)
        merged[key] = canonicalArtist
    }
    liveArtists
        .map { canonicalZweizweiArtistName(it) }
        .filter { it.isNotBlank() }
        .forEach { artist ->
            merged.putIfAbsent(musicArtistKey(artist), artist)
        }

    return merged.values.toList()
}

/** Crew-Zeichen auf der Künstlerseite (Owner, 05.12.2026). Wie iOS `artistAffiliationMark`:
 *  ZweiZwei-Crew → ZweiZwei-Logo, Yang D. Nash → Skydown-Logo, Adnan und J3r-ry (unabhängig) → keins. */
enum class ArtistAffiliation { Zweizwei, Skydown }

fun artistAffiliation(artist: String): ArtistAffiliation? = when (musicArtistKey(artist)) {
    "dangu", "dangu61", "janno", "mave", "mave040", "tangajoe", "tangajoe007", "thadude" -> ArtistAffiliation.Zweizwei
    "yangdnash", "ydnash" -> ArtistAffiliation.Skydown
    else -> null
}

fun musicArtistKey(artist: String): String {
    return artist
        .trim()
        .lowercase(Locale.ROOT)
        .replace(Regex("[^a-z0-9]+"), "")
}

fun canonicalZweizweiArtistName(artist: String): String {
    return when (musicArtistKey(artist)) {
        "janno" -> "JANNO"
        "mave", "mave040" -> "MAVE040"
        "tangajoe", "tangajoe007" -> "Tangajoe007"
        "dangu", "dangu61" -> "Dangu"
        "ydnash", "yangdnash" -> "Yang D. Nash"
        "thadude" -> "ThaDude"
        "adnan" -> "Adnan"
        "j3rry" -> "J3r-ry"
        "nicma", "nicmamusic" -> "NICMA MUSIC"
        else -> artist.trim()
    }
}
