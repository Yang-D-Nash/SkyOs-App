package com.nash.skyos.ui.model

/** Read-only global discovery over loaded public metadata; no player, provider or persistence operations. */
data class VideoCatalogQuery(
    val text: String = "", val channel: String = "", val format: String = "", val category: String = "",
    val artist: String = "", val songID: String = "", val artistPageID: String = "",
) {
    val isActive: Boolean get() = listOf(text, channel, format, category, artist, songID, artistPageID).any { it.isNotEmpty() }

    fun results(videos: List<VideoHubItem>, artists: VideoCatalogArtistIndex): List<VideoHubItem> =
        videos.filter { matches(it, artists) }

    fun matches(video: VideoHubItem, artists: VideoCatalogArtistIndex): Boolean {
        val credits = labels(video)
        val haystack = (listOf(video.title, video.projectName, video.notes, video.catalogChannel, video.catalogSongTitle) +
            credits + artists.searchNames(credits)).joinToString(" ")
        return (channel.isEmpty() || VideoCatalogQuery.channel(video) == channel) &&
            (format.isEmpty() || video.catalogFormat == format) &&
            (category.isEmpty() || video.catalogCategory == category) &&
            artists.matches(credits, artist, artistPageID) &&
            (songID.isEmpty() || video.catalogSongId == songID) && VideoCatalogSearchText.matches(text, haystack)
    }

    companion object {
        fun channel(video: VideoHubItem): String = video.catalogChannel.ifEmpty {
            video.projectName.takeIf { it == "Skydown" || it == "ZweiZwei" }.orEmpty()
        }
        private val titleAliases = listOf("MAVE040" to "MAVE040", "JANNO" to "JANNO", "DANGU" to "DANGU",
            "Tangajoe007" to "Tangajoe007", "NICMA MUSIC" to "NICMA MUSIC", "ThaDude" to "ThaDude",
            "Yang D.Nash" to "Yang D. Nash", "Yang D. Nash" to "Yang D. Nash", "Adnan" to "Adnan",
            "J3rry" to "J3r-ry", "J3r-ry" to "J3r-ry").map { (alias, name) ->
            Regex("(?<![\\p{L}\\p{N}])${Regex.escape(alias)}(?![\\p{L}\\p{N}])", RegexOption.IGNORE_CASE) to name
        }
        fun labels(video: VideoHubItem): List<String> = video.catalogArtists.ifEmpty {
            titleAliases.filter { it.first.containsMatchIn(video.title) }.map { it.second }.distinct().sorted()
        }
    }
}
