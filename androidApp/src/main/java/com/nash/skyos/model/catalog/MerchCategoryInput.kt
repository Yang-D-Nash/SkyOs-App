package com.nash.skyos.model.catalog

import java.text.Normalizer
import java.util.Locale

object MerchCategoryInput {
    fun slug(input: String, name: String, fallbackId: String): String {
        val result = Normalizer.normalize(input.ifBlank { name }.trim(), Normalizer.Form.NFD)
            .replace(Regex("\\p{M}+"), "").lowercase(Locale.ROOT).replace(Regex("[^a-z0-9]+"), "-").trim('-')
        require(result.length <= 120) { "Kurzkennung zu lang (maximal 120 Zeichen)." }
        return result.ifBlank { fallbackId }
    }
}
