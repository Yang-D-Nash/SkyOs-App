package com.nash.skyos.ui.help

data class AppFAQEntry(val id: String, val category: String, val question: String,
    val answer: String, val keywords: List<String>) {
    fun matches(query: String): Boolean {
        fun normalize(value: String) = java.text.Normalizer.normalize(value, java.text.Normalizer.Form.NFD)
            .replace(Regex("\\p{M}"), "").lowercase(java.util.Locale.ROOT)
        val words = normalize(query).split(Regex("[^\\p{L}\\p{N}]+" )).filter { it.length > 2 }
        if (words.isEmpty()) return query.isBlank()
        val haystack = normalize((listOf(question, category) + keywords).joinToString(" "))
        return words.any { haystack.contains(it) }
    }
}
