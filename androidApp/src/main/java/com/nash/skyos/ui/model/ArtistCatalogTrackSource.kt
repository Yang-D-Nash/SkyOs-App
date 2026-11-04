package com.nash.skyos.ui.model

import com.skydown.shared.model.Track
import java.net.URI

/** Current loaded work only. Derives a safe original link without constructing a player or transport. */
object ArtistCatalogTrackSource {
    fun focused(tracks: List<Track>, ready: Boolean, playback: MusicPreviewSessionState): Track? =
        if (!ready) null else tracks.firstOrNull(playback::isTrack) ?: tracks.firstOrNull()

    fun current(proposed: Track, tracks: List<Track>, ready: Boolean): Track? = if (!ready) null else
        SongVideoHandoff.currentTrack(proposed, tracks)?.takeIf { originalURL(it) == originalURL(proposed) }

    fun presentation(track: Track): Track = track.copy(externalUrl = originalURL(track))

    fun originalURL(track: Track): String? {
        val external = track.externalUrl?.trim()?.takeIf { value ->
            runCatching { URI(value) }.getOrNull()?.let { uri ->
                uri.scheme.equals("https", true) && !uri.host.isNullOrBlank() && uri.userInfo == null
            } == true
        }
        val trackID = track.spotifyTrackId?.trim()?.takeIf { Regex("^[A-Za-z0-9]{22}$").matches(it) }
        return external ?: trackID?.let { "https://open.spotify.com/track/$it" }
    }
}
