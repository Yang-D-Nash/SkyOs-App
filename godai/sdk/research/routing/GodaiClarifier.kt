package de.skydown.godai.sdk.routing

import de.skydown.godai.sdk.routing.GodaiRouter.Intent

/** One optional session per private conversation. Only routed results enter the original router flow. */
class GodaiClarifier {
    enum class Language { DE, EN }
    enum class Reason { MENTION, ALTERNATIVES, VAGUE }
    class Prompt internal constructor(val reason: Reason, choices: List<Intent>, internal val language: Language,
                                      val retry: Boolean) {
        val options: List<Intent> = java.util.Collections.unmodifiableList(choices.toList())
        private val de = language == Language.DE
        val labels: List<String> = java.util.Collections.unmodifiableList(options.map { label(it, de) })
        val question = when {
            retry -> if (de) "Bitte wähle eine Nummer oder brich ab." else "Choose a number or cancel."
            reason == Reason.MENTION -> if (de) "Meinst du das Wort oder möchtest du die Aufgabe ausführen?"
                                       else "Are you referring to the word or asking for the task?"
            reason == Reason.VAGUE -> if (de) "Was soll ich mit dem Text machen?" else "What should I do with the text?"
            else -> if (de) "Welche Aufgabe möchtest du?" else "Which task would you like?"
        }
    }
    sealed class Result {
        class Routed(val request: GodaiRouter.MultiAnalysis) : Result()
        class Selected(val intent: Intent, val original: String) : Result()
        class Ask(val prompt: Prompt) : Result()
        object Cancelled : Result()
        object Stale : Result()
        object Closed : Result()
    }
    private var pending: Pair<Prompt, String>? = null
    private var closed = false

    @Synchronized fun begin(original: String, language: Language): Result {
        if (closed) return Result.Closed
        pending = null
        val request = GodaiRouter.analyzeMultiple(original)
        if (request.analysis.decision !is GodaiRouter.Decision.Standard || request.orderedIntents.isNotEmpty())
            return Result.Routed(request)
        val text = normalize(original)
        val q = text.removePrefix(listOf("please ", "bitte ", "could you ", "can you ").firstOrNull { text.startsWith(it) } ?: "")
        fun ask(reason: Reason, options: List<Intent>): Result {
            val prompt = Prompt(reason,options,language,false)
            pending = prompt to original
            return Result.Ask(prompt)
        }
        if (excluded.containsMatchIn(q)) return Result.Routed(request)
        if (vague.matches(q)) return ask(Reason.VAGUE, listOf(Intent.SUMMARY, Intent.TRANSLATION, Intent.EXPLANATION))
        if (mention.matches(q)) {
            val action = verbs[q.substringBefore(' ')] ?: return Result.Routed(request)
            return ask(Reason.MENTION, listOf(Intent.UNKNOWN, action))
        }
        if (alternatives.containsMatchIn(q)) {
            val parts = q.replace(" oder ", " or ").split(" or ")
            if (parts.size == 2) {
                val a = verbs[parts[0].substringBefore(' ')]
                val b = verbs[parts[1].substringBefore(' ')]
                if (a != null && b != null && a != b) return ask(Reason.ALTERNATIVES, listOf(a,b))
            }
            return Result.Routed(request)
        }
        for ((intent, pattern) in precise) if (pattern.matches(q)) return Result.Selected(intent,original)
        return Result.Routed(request)
    }

    @Synchronized fun reply(prompt: Prompt, answer: String): Result {
        if (closed) return Result.Closed
        val current = pending
        if (current == null || current.first !== prompt) return Result.Stale
        pending = null
        if (answer.length > 96 || answer.encodeToByteArray().size > 96 || '\u0000' in answer) return Result.Cancelled
        val key = normalize(answer)
        if (key in listOf("cancel","abbrechen","stop","stopp","nein","no","neither","none","none of these","keine davon","weder noch","keins davon")) return Result.Cancelled
        for ((index, option) in prompt.options.withIndex()) {
            if (key == (index+1).toString() || replies[option]?.contains(key) == true)
                return if (option == Intent.UNKNOWN) Result.Cancelled else Result.Selected(option,current.second)
        }
        if (prompt.retry) return Result.Cancelled
        val retry = Prompt(prompt.reason,prompt.options,prompt.language,true)
        pending = retry to current.second
        return Result.Ask(retry)
    }

    @Synchronized fun clear() { pending = null }
    @Synchronized fun close() { pending = null; closed = true }

    private companion object {
        val spaces = Regex("""[\s\p{Z}\u0085]+""")
        fun normalize(text: String) = text.replace(spaces," ").trim().lowercase().trim { it in ".?!" }
        fun label(intent: Intent, de: Boolean) = when (intent) {
            Intent.SUMMARY -> if (de) "Zusammenfassen" else "Summarize"
            Intent.TRANSLATION -> if (de) "Übersetzen" else "Translate"
            Intent.CREATIVE -> if (de) "Schreiben" else "Write"
            Intent.CALCULATION -> if (de) "Berechnen" else "Calculate"
            Intent.EXPLANATION -> if (de) "Erklären" else "Explain"
            else -> if (de) "Nur das Wort" else "Just the word"
        }
    // Vocabulary for the optional clarification session.
        val excluded = Regex("""[„“”"'«»‘’:#;()\x60]|(?:^| )(?:not|never|nicht|kein|keine|keinen|and|und)(?: |$)""")
        val mention = Regex("""^[^ ]+ (?:is|was|appears|appeared|means|ist|war|bedeutet|steht|erscheint) .+$""")
        val vague = Regex("""^(?:bearbeite|überarbeite) (?:das|den text|diesen text)$|^(?:process|work on|edit) (?:this|the text|this text)$""")
        val alternatives = Regex(""" (?:oder|or) """)
        val verbs = mapOf(
            "write" to Intent.CREATIVE,
            "draft" to Intent.CREATIVE,
            "compose" to Intent.CREATIVE,
            "schreib" to Intent.CREATIVE,
            "schreibe" to Intent.CREATIVE,
            "verfasse" to Intent.CREATIVE,
            "schreiben" to Intent.CREATIVE,
            "summarize" to Intent.SUMMARY,
            "summarise" to Intent.SUMMARY,
            "fasse" to Intent.SUMMARY,
            "zusammenfassen" to Intent.SUMMARY,
            "translate" to Intent.TRANSLATION,
            "übersetze" to Intent.TRANSLATION,
            "uebersetze" to Intent.TRANSLATION,
            "übersetzen" to Intent.TRANSLATION,
            "explain" to Intent.EXPLANATION,
            "erkläre" to Intent.EXPLANATION,
            "erklär" to Intent.EXPLANATION,
            "erklären" to Intent.EXPLANATION,
            "calculate" to Intent.CALCULATION,
            "compute" to Intent.CALCULATION,
            "berechne" to Intent.CALCULATION,
            "berechnen" to Intent.CALCULATION
        )
        val replies = mapOf(
            Intent.CREATIVE to listOf("schreiben", "write", "draft", "kreativ"),
            Intent.SUMMARY to listOf("summary", "zusammenfassen", "zusammenfassung", "summarize", "summarise", "kurzfassung"),
            Intent.TRANSLATION to listOf("translation", "translate", "übersetzen", "übersetzung", "uebersetzen"),
            Intent.EXPLANATION to listOf("explain", "erklären", "erklärung", "explanation"),
            Intent.CALCULATION to listOf("berechnen", "rechnen", "calculate", "calculation"),
            Intent.UNKNOWN to listOf("just the word", "nur das wort", "keine aufgabe", "neither", "weder noch")
        )
        val precise = listOf(
            Intent.SUMMARY to Regex("""^(?:(?:write|draft) (?:a|the) (?:(?:short|concise|brief) )?summary of|(?:schreib|schreibe|verfasse) (?:eine|die) (?:kurze )?(?:zusammenfassung|kurzfassung) (?:von|des|der|zum)) .+$"""),
            Intent.TRANSLATION to Regex("""^(?:(?:write|draft) (?:a|the) (?:(?:english|german|french|spanish) )?translation of|(?:schreib|schreibe|verfasse) (?:eine|die) (?:(?:deutsche|englische|französische|spanische) )?übersetzung (?:von|des|der)) .+$"""),
            Intent.CALCULATION to Regex("""^what does [0-9]{1,9} (?:plus|minus|times|divided by) [0-9]{1,9} equal$""")
        )
    }
}
