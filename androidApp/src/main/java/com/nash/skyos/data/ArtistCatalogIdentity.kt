package com.nash.skyos.data

import java.text.Normalizer
import java.util.Locale

/** Credit/lookup history, not provider IDs or a new authority for remote catalog ownership. */
object ArtistCatalogIdentity {
    const val maximumNames = 12
    fun isSeed(value: String): Boolean = key(value) in setOf("janno", "mave040", "tangajoe007", "dangu",
        "yangdnash", "thadude", "adnan", "j3rry", "nicmamusic")
    fun key(value: String): String {
        val normalized = Normalizer.normalize(value, Normalizer.Form.NFD)
            .replace(Regex("\\p{M}+"), "").lowercase(Locale.ROOT)
        val key = buildString { normalized.codePoints().filter { Character.isLetterOrDigit(it) }.forEach(::appendCodePoint) }
        return when (key) {
            "mave" -> "mave040"
            "dangu61" -> "dangu"
            "tangajoe" -> "tangajoe007"
            "ydnash" -> "yangdnash"
            "nicma" -> "nicmamusic"
            else -> key
        }
    }
    fun names(current: String, preserved: List<String>): List<String> =
        ((preserved.takeIf(::validPreserved) ?: emptyList()) + current).filter { key(it).isNotEmpty() }.distinctBy(::key)

    fun lookupName(current: String, preserved: List<String>): String = preserved.takeIf(::validPreserved)?.firstOrNull() ?: current

    fun matches(credit: String, current: String, preserved: List<String>): Boolean {
        val expected = key(credit)
        return expected.isNotEmpty() && names(current, preserved).any { key(it) == expected }
    }
    fun matchingIndex(credit: String, candidates: List<List<String>>): Int? =
        candidates.indices.filter { index -> candidates[index].any { key(it) == key(credit) && key(it).isNotEmpty() } }.singleOrNull()

    fun validPreserved(value: Any?): Boolean = value is List<*> && value.size in 1..maximumNames &&
        value.all { it is String && it.isNotEmpty() && it == it.trim() && it.length <= 64 && key(it).isNotEmpty() } &&
        value.distinct().size == value.size

    /** A regular legacy save keeps the field absent. Existing raw prefix is never normalized or truncated. */
    fun preserving(previous: String, stored: List<String>?, desired: String): List<String>? {
        val baseline = previous.trim()
        val next = desired.trim()
        if (stored != null && !validPreserved(stored) ||
            baseline != next && (!validPreserved(listOf(baseline)) || !validPreserved(listOf(next)))) {
            throw ArtistCatalogIdentityFailure.Invalid
        }
        if (baseline == next) return stored
        val result = stored.orEmpty().toMutableList()
        for (name in listOf(baseline, next)) if (result.none { key(it) == key(name) }) result += name
        if (result.size > maximumNames) throw ArtistCatalogIdentityFailure.Full
        return result
    }
}

sealed class ArtistCatalogIdentityFailure : IllegalArgumentException() {
    data object Invalid : ArtistCatalogIdentityFailure()
    data object Full : ArtistCatalogIdentityFailure()
}
