package com.nash.skyos.ui.model

import java.net.URI

internal object ProductionPackageLink {
    private const val prefix = "/paket/"
    private val idPattern = Regex("[a-z0-9][a-z0-9-]{0,62}")

    fun packageId(raw: String): String? {
        val uri = runCatching { URI(raw) }.getOrNull() ?: return null
        if (uri.scheme != "https" || uri.host != "skydown-a6add.web.app" ||
            uri.rawUserInfo != null || uri.port != -1 || uri.rawQuery != null ||
            uri.rawFragment != null || uri.rawPath?.startsWith(prefix) != true) return null
        return uri.rawPath.removePrefix(prefix).takeIf(idPattern::matches)
    }
}
