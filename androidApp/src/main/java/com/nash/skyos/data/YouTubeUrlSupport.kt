package com.nash.skyos.data

import android.net.Uri
import java.util.Locale

fun normalizeYouTubeUrl(rawUrl: String): String? {
    val trimmed = rawUrl.trim()
    if (trimmed.isBlank()) return null

    val normalized = if (trimmed.startsWith("http://", ignoreCase = true) || trimmed.startsWith("https://", ignoreCase = true)) {
        trimmed
    } else {
        "https://$trimmed"
    }

    val uri = runCatching { Uri.parse(normalized) }.getOrNull() ?: return null
    val host = uri.host?.lowercase(Locale.ROOT).orEmpty()
    return normalized.takeIf { isYouTubeHost(host) && uri.scheme?.lowercase(Locale.ROOT) in setOf("https", "http") &&
        uri.userInfo == null && uri.port in setOf(-1, 443) }
}

fun resolveYouTubeVideoId(rawUrl: String): String? {
    val normalizedUrl = normalizeYouTubeUrl(rawUrl) ?: return null
    val uri = Uri.parse(normalizedUrl)
    val host = uri.host?.lowercase(Locale.ROOT).orEmpty()

    if (host == "youtu.be" || host.endsWith(".youtu.be")) {
        return uri.pathSegments.firstOrNull()?.takeIfYouTubeId()
    }

    uri.getQueryParameter("v")?.takeIfYouTubeId()?.let { return it }
    uri.getQueryParameter("vi")?.takeIfYouTubeId()?.let { return it }

    val parts = uri.pathSegments
    val marker = parts.indexOfFirst { it.lowercase(Locale.ROOT) in setOf("embed", "shorts", "live") }
    return if (marker >= 0) parts.getOrNull(marker + 1)?.takeIfYouTubeId() else null
}

fun resolveYouTubeEmbedUrl(rawUrl: String): String? {
    val videoId = resolveYouTubeVideoId(rawUrl) ?: return null
    return "https://www.youtube-nocookie.com/embed/$videoId?playsinline=1&rel=0&modestbranding=1&controls=1"
}

fun resolveYouTubeExternalUrl(rawUrl: String): String? {
    val videoId = resolveYouTubeVideoId(rawUrl) ?: return null
    return "https://www.youtube.com/watch?v=$videoId"
}

fun resolveYouTubeThumbnailUrl(rawUrl: String): String? {
    val videoId = resolveYouTubeVideoId(rawUrl) ?: return null
    return "https://img.youtube.com/vi/$videoId/mqdefault.jpg"
}

private fun isYouTubeHost(host: String): Boolean {
    return host == "youtu.be" ||
        host.endsWith(".youtu.be") ||
        host == "youtube.com" ||
        host.endsWith(".youtube.com") ||
        host == "youtube-nocookie.com" ||
        host.endsWith(".youtube-nocookie.com")
}

private fun String.takeIfYouTubeId(): String? {
    val trimmed = trim()
    return trimmed.takeIf { Regex("[A-Za-z0-9_-]{11}").matches(it) }
}
