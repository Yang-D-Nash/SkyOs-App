package com.nash.skyos.ui.model

import com.skydown.shared.model.Track
import java.net.URI
import java.text.Normalizer
import java.util.Locale

/** A related-clip tap must still belong to the exact current audio work, not an old row or display label. */
object SongVideoHandoff {
    fun resolve(video: VideoHubItem, track: Track, currentTracks: List<Track>, videos: List<VideoHubItem>): VideoHubItem? {
        val current = currentTrack(track, currentTracks) ?: return null
        return currentVideo(video, relatedVideos(current, videos))
    }
    /** Preview/provider taps reuse the same exact loaded-source rule as related-video taps. */
    fun currentTrack(proposed: Track, tracks: List<Track>): Track? = tracks
        .filter { sameSource(it, proposed) }.singleOrNull()
    fun currentVideo(proposed: VideoHubItem, videos: List<VideoHubItem>): VideoHubItem? = videos
        .filter { it.isPublic && it.id == proposed.id }.singleOrNull()?.takeIf { it.openUrl == proposed.openUrl }

    fun relatedVideos(track: Track, videos: List<VideoHubItem>): List<VideoHubItem> {
        val title = titleKey(track.trackName)
        if (title.isEmpty()) return emptyList()
        return videos.filter { it.isPublic && titleKey(it.catalogSongTitle.ifBlank { it.title }) == title }
    }
    private fun sameSource(left: Track, right: Track): Boolean = left.trackId == right.trackId &&
        left.artistId == right.artistId && left.spotifyTrackId == right.spotifyTrackId &&
        left.spotifyArtistId == right.spotifyArtistId && audioSource(left) == audioSource(right)

    private fun audioSource(track: Track): String {
        val url = runCatching { URI(track.previewUrl.orEmpty()) }.getOrNull()
        return if (url?.scheme.equals("https", ignoreCase = true) && !url?.host.isNullOrEmpty() && url.userInfo == null)
            "preview:$url" else "external:${track.externalUrl.orEmpty()}"
    }
    private fun titleKey(value: String): String = Normalizer.normalize(value, Normalizer.Form.NFD)
        .replace(Regex("\\p{M}+"), "").lowercase(Locale.ROOT)
        .split(Regex("[^\\p{L}\\p{N}]+")).filter { it.isNotEmpty() }.joinToString("-")
}
