package com.nash.skyos.ui.model

import java.text.Normalizer
import java.util.Locale

/** Same word-wise, case/diacritic-insensitive search contract as iOS VideoCatalogQuery. */
object VideoCatalogSearch {
    private val marks = Regex("\\p{M}+")
    private val whitespace = Regex("\\s+")

    private fun fold(value: String) = Normalizer.normalize(value, Normalizer.Form.NFD)
        .replace(marks, "").lowercase(Locale.GERMAN)

    fun matches(query: String, text: String): Boolean {
        val haystack = fold(text)
        return query.trim().split(whitespace).filter { it.isNotEmpty() }
            .all { haystack.contains(fold(it)) }
    }
}
