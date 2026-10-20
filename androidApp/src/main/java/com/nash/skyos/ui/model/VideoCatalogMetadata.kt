package com.nash.skyos.ui.model

import java.text.Normalizer
import java.util.Locale

data class VideoCatalogMetadata(
    val songTitle: String = "",
    val songId: String = "",
    val artists: List<String> = emptyList(),
    val format: String = "",
    val channel: String = "",
    val category: String = "",
) {
    fun normalized(): VideoCatalogMetadata {
        val title = songTitle.trim().take(180)
        val credits = artists.map { it.trim().take(100) }.filter { it.isNotBlank() }.distinct().sorted().take(20)
        val id = songId.trim().take(256).ifBlank {
            if (title.isBlank()) "" else "song:" + (credits.map(::key) + key(title)).joinToString("-")
        }
        return copy(songTitle = title, songId = id, artists = credits,
            format = format.takeIf { it in listOf("videos", "shorts", "streams") }.orEmpty(),
            channel = channel.trim().take(100),
            category = category.takeIf { it in listOf("music", "performance", "backstage", "film") }.orEmpty())
    }

    fun fields(): Map<String, Any> = normalized().let {
        mapOf("catalogSongTitle" to it.songTitle, "catalogSongID" to it.songId,
            "catalogArtistNames" to it.artists, "sourceContentKind" to it.format,
            "catalogChannel" to it.channel, "catalogCategory" to it.category)
    }

    private fun key(value: String) = Normalizer.normalize(value, Normalizer.Form.NFD)
        .replace(Regex("\\p{M}+"), "").lowercase(Locale.ROOT)
        .split(Regex("[^\\p{L}\\p{N}]+")).filter { it.isNotBlank() }.joinToString("-")
}

fun VideoHubItem.catalogMetadata() = VideoCatalogMetadata(catalogSongTitle, catalogSongId,
    catalogArtists, catalogFormat, catalogChannel, catalogCategory)
