package com.nash.skyos.data

import de.skydown.godai.sdk.Godai

/** Closed grammar, not a general language parser. Only SDK compare may decide. */
internal object GodaiComparison {
    private val relations = listOf(
        listOf("größer", "kleiner"), listOf("älter", "jünger"), listOf("schneller", "langsamer"),
        listOf("früher", "später"), listOf("teurer", "günstiger"), listOf("höher", "niedriger"),
        listOf("larger", "smaller"), listOf("older", "younger"), listOf("faster", "slower"),
        listOf("earlier", "later"), listOf("more expensive", "cheaper"), listOf("higher", "lower"),
    )
    private val spaces = Regex("""[\s\p{Z}\u0085]+""")
    private val namePattern = Regex("[A-Za-z][A-Za-z0-9_]{0,31}")

    fun answer(input: String): String? {
        if (input.toByteArray().size > 2048 || '.' !in input || !input.endsWith('?')) return null
        val parts = input.dropLast(1).split('.')
        fun words(part: String) = part.trim().split(spaces)
        val question = words(parts.last())
        if (question.size !in 5..6) return null
        val de = question.first().lowercase() == "ist"
        val verb = if (de) "ist" else "is"
        val link = if (de) "als" else "than"
        if (words(parts.first()).getOrNull(1)?.lowercase() != verb) return null
        if (question.first().lowercase() != verb || question[question.size - 2].lowercase() != link) return null
        fun term(tokens: List<String>) = tokens.subList(2, tokens.size - 2).joinToString(" ").lowercase()
        val axis = relations.indexOfFirst { term(question) in it }
        if (axis < 0 || (axis < 6) != de) return null
        val unknown = if (de) "Das lässt sich aus diesen Angaben nicht ableiten." else "That doesn't follow from the information given."
        val unavailable = if (de) "Diesen Vergleich kann ich gerade nicht prüfen." else "I can't verify this comparison right now."
        if (parts.size > 17) return unavailable
        val names = mutableListOf<String>()
        fun label(name: String): String? {
            if (!namePattern.matches(name)) return null
            val index = names.indexOf(name)
            if (index >= 0) return "v$index"
            if (names.size >= 32 || names.any { it.equals(name, ignoreCase = true) }) return null
            names.add(name)
            return "v" + names.lastIndex
        }
        fun edge(tokens: List<String>, asking: Boolean): String? {
            if (tokens.size !in 5..6 || tokens[if (asking) 0 else 1].lowercase() != verb ||
                tokens[tokens.size - 2].lowercase() != link) return null
            val a = label(tokens[if (asking) 1 else 0]) ?: return null
            val b = label(tokens.last()) ?: return null
            val direction = relations[axis].indexOf(term(tokens))
            if (direction < 0) return null
            return a + (if (direction == 0) ">" else "<") + b
        }
        val edges = parts.dropLast(1).map { edge(words(it), false) ?: return unknown }
        val query = edge(question, true) ?: return unknown
        val result = Godai.resolve(edges.joinToString(",") + "." + query + "?", setOf(Godai.Tool.COMPARE))
        if (result.evidence == Godai.Evidence.CONTRADICTION || result.status == Godai.Status.CONFLICT)
            return if (de) "Die Angaben widersprechen sich." else "The statements contradict each other."
        if (result.evidence == Godai.Evidence.INSUFFICIENT) return unknown
        if (result.status != Godai.Status.OK || result.evidence != Godai.Evidence.DERIVED) return unavailable
        val statement = (listOf(question[1], verb) + question.drop(2)).joinToString(" ")
        return when (result.text) {
            "yes" -> (if (de) "Ja. " else "Yes. ") + statement + "."
            "no" -> if (de) "Nein. Das widerspricht der angegebenen Reihenfolge." else "No. That contradicts the given order."
            else -> unknown
        }
    }
}
