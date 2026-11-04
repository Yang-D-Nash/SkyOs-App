package com.nash.skyos.ui.model

import java.net.URI

/** Browser handoff only. A user link never becomes a privileged wrapper navigation. */
object YouTubeExternalLinkPolicy {
    fun destination(raw: String?, userGesture: Boolean, mainFrame: Boolean = true): String? {
        if (!userGesture || !mainFrame || raw.isNullOrEmpty()) return null
        val url = runCatching { URI(raw) }.getOrNull() ?: return null
        return raw.takeIf { url.scheme.equals("https", ignoreCase = true) && !url.host.isNullOrEmpty() &&
            url.userInfo == null && url.port in setOf(-1, 443) }
    }
}
