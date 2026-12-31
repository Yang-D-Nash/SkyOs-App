package godai.core

/** Pure lookup on the host's public, bundled material. Never caches queries. */
class GuideIndex(
    private val shortcuts: Map<String, String>,
    private val sections: Map<String, List<String>>,
    private val packages: List<Fact>,
    private val groups: List<Fact>,
    private val films: List<Fact>,
    private val topics: List<Fact>,
    private val unknown: String,
) {
    data class Fact(val aliases: List<String>, val answer: String)

    fun answer(question: String): String? {
        val input = question.trim()
        shortcuts[input]?.let { return it }
        val query = normalized(input)
        if (query.isEmpty()) return null
        fun matches(phrase: String): Boolean {
            val term = normalized(phrase)
            return term.isNotEmpty() && (" $term " in " $query " ||
                (term.any { it.code in 0x3040..0x9fff } && term in query))
        }
        val branded = matches("skydown") || matches("godai")
        fun best(entries: List<Fact>, exactOnly: Boolean = false): String? {
            val scored = entries.map { entry ->
                val score = entry.aliases.filter { if (exactOnly) normalized(it) == query else matches(it) }
                    .maxOfOrNull { normalized(it).length } ?: 0
                score to entry.answer
            }
            val highest = scored.maxOfOrNull { it.first } ?: return null
            if (highest == 0) return null
            return scored.filter { it.first == highest }.joinToString("\n\n") { it.second }
        }

        best(films, !branded && !matches("film") && !matches("video") &&
            !matches("musikvideo") && !matches("mave040") && !matches("tangajoe007"))?.let { return it }
        best(packages)?.let { return it }
        best(groups)?.let { return it }
        for (key in listOf("films", "prices", "services")) {
            if (sections[key]?.any(::matches) == true) return shortcuts["#$key"]
        }
        best(topics, !branded && !matches("zweizwei") &&
            !matches("yang movies") && !matches("zwei zwei"))?.let { return it }
        if (query in listOf("skydown", "was ist skydown", "what is skydown", "wer ist skydown")) {
            return shortcuts["#skydown"]
        }
        return if (branded) unknown else null
    }

    private fun normalized(value: String): String = value.lowercase().map {
        if (it.isLetterOrDigit()) it else ' '
    }.joinToString("").split(' ').filter(String::isNotEmpty).joinToString(" ")
}
