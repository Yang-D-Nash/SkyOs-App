package com.nash.skyos.ui.model

import org.json.JSONObject
import java.util.Locale

/** Display-only copy; the unlocalized catalog owns prices, routes, IDs and request payloads. */
internal class ProductionPackageCopy(resource: JSONObject?, val locale: Locale) {
    val version: String? = resource?.optString("version")?.takeIf(String::isNotBlank)
    private val locales = resource?.optJSONObject("locales")
    private val words = locales?.optJSONObject(locale.language) ?: locales?.optJSONObject("en")

    operator fun get(key: String): String = words?.optString(key) ?: when (key) {
        "loadError" -> "Could not load packages"
        "loadBody" -> "Nothing was sent. Close and reopen this screen."
        "close" -> "Close"
        else -> ""
    }

    fun format(key: String, value: String): String = get(key).replace("{value}", value)
}
