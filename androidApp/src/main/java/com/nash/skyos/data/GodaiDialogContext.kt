package com.nash.skyos.data

import de.skydown.godai.sdk.Godai
import de.skydown.godai.sdk.routing.GodaiRouter
import de.skydown.godai.sdk.routing.GodaiRouter.Decision

/** Owned by one turn at a time; never shared with an in-flight replacement. */
internal class GodaiDialogContext {
    private enum class Topic { CAPITAL, ELEMENT, OTHER }
    private var topic = Topic.OTHER
    private var fact: Godai.Answer? = null
    private var numbers = emptyList<String>()

    fun route(input: String): Decision {
        val body = input.trim().replace(spaces, " ").lowercase().removeSuffix("?")
        if (numbers.size < 2 && (body.startsWith("und das vorletzte ergebnis ") || body.startsWith("and the previous result "))) {
            fact = null
            topic = Topic.OTHER
            numbers = emptyList()
            return Decision.Abstain(Godai.Status.OK, Godai.Evidence.INSUFFICIENT)
        }
        if (body in citations) {
            fact?.let { return Decision.Fact(it) }
            numbers = emptyList()
            topic = Topic.OTHER
            return Decision.Abstain(Godai.Status.NO_MATCH, Godai.Evidence.INSUFFICIENT)
        }
        val query = expand(body) ?: input
        val decision = GodaiRouter.route(query)
        when {
            decision is Decision.Fact -> {
                val text = query.lowercase()
                topic = when {
                    "hauptstadt" in text || "capital" in text -> Topic.CAPITAL
                    "symbol" in text -> Topic.ELEMENT
                    else -> Topic.OTHER
                }
                fact = decision.answer
                numbers = emptyList()
            }
            decision is Decision.Rule && decision.answer.evidence == Godai.Evidence.CALCULATED &&
                integer.matches(decision.answer.text) -> {
                fact = null
                topic = Topic.OTHER
                numbers = numbers.takeLast(1) + decision.answer.text
            }
            else -> {
                numbers = emptyList()
                fact = null
                topic = Topic.OTHER
                if (decision is Decision.Standard && query != input)
                    return Decision.Abstain(Godai.Status.OK, Godai.Evidence.INSUFFICIENT)
            }
        }
        return decision
    }

    private fun expand(body: String): String? {
        val de = body.startsWith("und ")
        if (!de && !body.startsWith("and ")) return null
        val tail = body.drop(4)
        if (numbers.isNotEmpty()) {
            val marker = if (de) "das vorletzte ergebnis " else "the previous result "
            val prior = tail.startsWith(marker)
            val operation = tail.removePrefix(marker)
            if (!(if (de) german else english).matches(operation)) return null
            val n = numbers.getOrNull(numbers.size - (if (prior) 2 else 1)) ?: return null
            return (if (de) "Was ist " else "What is ") + n + " " + operation + "?"
        }
        if (topic == Topic.OTHER) return null
        val capital = topic == Topic.CAPITAL
        val prefix = if (capital) (if (de) "von " else "of ") else (if (de) "für " else "for ")
        val rest = tail.removePrefix(prefix)
        if (rest.length !in 1..60 || !rest.all { it.isLetter() || it in "-' " } ||
            (' ' in rest && !tail.startsWith(prefix))) return null
        val start = if (capital) (if (de) "hauptstadt von " else "capital of ")
            else (if (de) "elementsymbol von " else "element symbol for ")
        return start + rest + "?"
    }

    private companion object {
        val spaces = Regex("""[\s\p{Z}\u0085]+""")
        val citations = setOf("quelle", "welche quelle", "woher weißt du das", "source", "which source",
            "what's your source", "woher hast du das")
        val integer = Regex("[0-9]{1,9}")
        val german = Regex("(mal|geteilt durch|[×*/÷]) [0-9]{1,9}")
        val english = Regex("(times|divided by|[×*/÷]) [0-9]{1,9}")
    }
}
