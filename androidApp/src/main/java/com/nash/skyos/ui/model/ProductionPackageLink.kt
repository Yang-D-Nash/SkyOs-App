package com.nash.skyos.ui.model

import java.net.URI

internal object ProductionPackageLink {
    private const val prefix = "/paket/"
    private val hosts = setOf("skydown-a6add.web.app", "www.skydown.de")
    private val idPattern = Regex("[a-z0-9][a-z0-9-]{0,62}")

    fun packageId(raw: String): String? {
        val uri = runCatching { URI(raw) }.getOrNull() ?: return null
        if (uri.scheme != "https" || uri.rawAuthority !in hosts || uri.rawQuery != null ||
            uri.rawFragment != null || uri.rawPath?.startsWith(prefix) != true) return null
        return uri.rawPath.removePrefix(prefix).takeIf(idPattern::matches)
    }
}
