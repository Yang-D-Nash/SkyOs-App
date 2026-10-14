package com.nash.skyos.data

import java.text.Normalizer
import java.util.Locale

object MusicArtistSearch {
    fun filter(artists: List<String>, query: String): List<String> {
        val value = normalize(query)
        return if (value.isEmpty()) artists else artists.filter { normalize(it).contains(value) }
    }

    private fun normalize(value: String): String = Normalizer.normalize(value, Normalizer.Form.NFD)
        .replace(Regex("\\p{M}+"), "").lowercase(Locale.ROOT)
        .trim().replace(Regex("\\s+"), " ")
}
