package com.nash.skyos.util

import java.util.Locale

/** UI language the app shows ("de", "es", …); the server uses it as the AI answer language. */
object AppLanguage {
    private val supported = setOf("de", "en", "es", "fr", "it", "ja", "nl", "pl", "pt", "tr")

    /** Unsupported device languages fall back to English, which is what the default `values` resources show. */
    val code: String
        get() = Locale.getDefault().language.lowercase(Locale.ROOT).takeIf { it in supported } ?: "en"
}
