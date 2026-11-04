package com.nash.skyos.ui.model

import java.text.Normalizer
import java.util.Locale

/** Global video-catalog text only. Identity matching and other features' searches keep their own contracts. */
object VideoCatalogSearchText {
    private val marks = Regex("\\p{M}+")
    fun fold(value: String): String = Normalizer.normalize(value, Normalizer.Form.NFD)
        .replace(marks, "").lowercase(Locale.ROOT)

    fun matches(query: String, text: String): Boolean {
        val haystack = fold(text)
        return words(query).all { haystack.contains(fold(it)) }
    }

    private fun words(value: String): List<String> = buildList {
        var start = 0
        value.forEachIndexed { index, character ->
            if (separator(character)) {
                if (index > start) add(value.substring(start, index))
                start = index + 1
            }
        }
        if (start < value.length) add(value.substring(start))
    }

    private fun separator(value: Char): Boolean = when (value.code) {
        in 0x9..0xD, 0x20, 0x85, 0xA0, 0x1680, in 0x2000..0x200A, 0x2028, 0x2029, 0x202F, 0x205F, 0x3000 -> true
        else -> false
    }
}
