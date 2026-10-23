package com.nash.skyos.ui.model

import java.net.URI

/** Matches iOS artist destinations; a stored full URL must not be concatenated as an ID. */
fun canonicalSpotifyArtistUrl(raw: String?): String? {
    val value = raw?.trim()?.takeIf { it.isNotEmpty() } ?: return null
    val artistId = Regex("^[A-Za-z0-9]{22}$")
    val id = when {
        value.startsWith("spotify:artist:") -> value.removePrefix("spotify:artist:")
        artistId.matches(value) -> value
        else -> {
            val uri = runCatching { URI(value) }.getOrNull() ?: return null
            if (!uri.scheme.equals("https", true) || !uri.host.equals("open.spotify.com", true) ||
                uri.userInfo != null || uri.port !in listOf(-1, 443)) return null
            val segments = uri.path.orEmpty().split('/').filter { it.isNotEmpty() }
                .let { if (it.firstOrNull()?.startsWith("intl-") == true) it.drop(1) else it }
            if (segments.size != 2 || segments[0] != "artist") return null
            segments[1]
        }
    }
    return if (artistId.matches(id)) "https://open.spotify.com/artist/$id" else null
}
