package de.skydown.godai.sdk.routing

import de.skydown.godai.sdk.Godai

/** Optional, stateless companion for RC.1. Only Standard permits local generation. */
object GodaiRouter {
    sealed class Decision {
        data class Command(val original: String) : Decision()
        data class Standard(val original: String) : Decision()
        data class Fact(val answer: Godai.Answer) : Decision()
        data class Rule(val answer: Godai.Answer) : Decision()
        data class Abstain(val status: Godai.Status, val evidence: Godai.Evidence) : Decision()
    }

    /** Descriptive only. The host must always dispatch on decision. */
    enum class Intent {
        COMMAND, FACT, CALCULATION, REASONING, INSTRUCTION,
        EXPLANATION, CREATIVE, SUMMARY, TRANSLATION, UNKNOWN
    }

    class Analysis internal constructor(val intent: Intent, val decision: Decision)

    fun analyze(original: String): Analysis {
        val decision = route(original)
        val intent = when (decision) {
            is Decision.Command -> Intent.COMMAND
            is Decision.Fact -> Intent.FACT
            is Decision.Rule -> when (decision.answer.source) {
                "sdk/arithmetic", "native/quantities.hpp" -> Intent.CALCULATION
                "native/order.hpp", "native/inference.hpp" -> Intent.REASONING
                "sdk/instructions" -> Intent.INSTRUCTION
                else -> Intent.UNKNOWN
            }
            is Decision.Abstain -> when {
                decision.status == Godai.Status.NO_MATCH &&
                    decision.evidence == Godai.Evidence.INSUFFICIENT -> Intent.FACT
                decision.status == Godai.Status.OK && decision.evidence in
                    listOf(Godai.Evidence.INSUFFICIENT, Godai.Evidence.CONTRADICTION) -> Intent.REASONING
                else -> Intent.UNKNOWN
            }
            is Decision.Standard -> {
                val query = normalizedQuery(original)
                if (arithmetic(query) != null) Intent.CALCULATION else freeIntent(query)
            }
        }
        return Analysis(intent, decision)
    }

    class MultiAnalysis internal constructor(
        val analysis: Analysis,
        /** Empty unless the whole request has a supported sequence. Never executable. */
        val orderedIntents: List<Intent>
    )

    fun analyzeMultiple(original: String): MultiAnalysis {
        val analysis = analyze(original)
        val intents = if (analysis.decision is Decision.Standard) sequence(normalizedQuery(original)) else emptyList()
        return MultiAnalysis(analysis, intents)
    }

    enum class Input { INSTRUCTION, SELECTED_TEXT, PREVIOUS }
    class Step internal constructor(val intent: Intent, val instruction: String, val input: Input)
    enum class Stop { UNSUPPORTED, UNAVAILABLE, INVALID_INPUT, FAILED, CANCELLED }
    sealed class Execution {
        class Completed(val text: String) : Execution()
        class Stopped(val reason: Stop, val index: Int) : Execution()
    }
    fun interface LocalHandler {
        fun run(step: Step, input: String?): String?
    }

    /** Explicit linear pipeline. No plan is inferred from generated text. */
    fun plan(original: String): List<Step> {
        val intents = analyzeMultiple(original).orderedIntents
        if (intents.isEmpty()) return emptyList()
        val text = original.replace(spaces, " ").trim()
        val parts = Regex(separator.pattern, RegexOption.IGNORE_CASE).split(text)
        if (parts.size != intents.size) return emptyList()
        return intents.mapIndexed { i, intent ->
            val instruction = parts[i].trim()
            if (intent == Intent.CALCULATION && (i != 0 || arithmetic(normalizedQuery(instruction)) == null))
                return emptyList()
            val input = when {
                i > 0 -> Input.PREVIOUS
                intent == Intent.SUMMARY || intent == Intent.TRANSLATION -> Input.SELECTED_TEXT
                else -> Input.INSTRUCTION
            }
            Step(intent, instruction, input)
        }
    }

    private fun validText(text: String): Boolean {
        if (text.length > 2048 || '\u0000' in text || text.all { it.isWhitespace() || it == '\u0085' }) return false
        return try { text.encodeToByteArray(throwOnInvalidSequence = true).size <= 2048 }
        catch (_: java.nio.charset.CharacterCodingException) { false }
    }

    enum class Issue { NUMBERS, MISSING_TERM, FORBIDDEN_TERM }
    class Terms(val required: List<String> = emptyList(), val forbidden: List<String> = emptyList())
    fun interface Repair {
        fun run(step: Step, input: String?, issue: Issue): String?
    }
    private val numeral = Regex("""[+−-]?[0-9]+(?:[.,][0-9]+)*%?""")
    private fun numbers(text: String) = numeral.findAll(text).groupingBy { it.value }.eachCount()

    private fun issue(step: Step, input: String?, output: String, terms: Terms?): Issue? {
        if (input != null && (step.intent == Intent.SUMMARY || step.intent == Intent.TRANSLATION)) {
            val source = numbers(input)
            val target = numbers(output)
            if (target.any { it.value > (source[it.key] ?: 0) } ||
                (step.intent == Intent.TRANSLATION && source != target)) return Issue.NUMBERS
        }
        if (terms != null) {
            if (terms.forbidden.any { output.contains(it, ignoreCase = true) }) return Issue.FORBIDDEN_TERM
            if (!terms.required.all { output.contains(it, ignoreCase = true) }) return Issue.MISSING_TERM
        }
        return null
    }

    /** Terms are explicit constraints on zero-based text steps. No implicit model or retries. */
    fun executeValidated(original: String, selectedText: String? = null,
                         handlers: Map<Intent, LocalHandler>, terms: Map<Int, Terms> = emptyMap(),
                         repair: Repair? = null, cancelled: () -> Boolean = { false }): Execution =
        run(original, selectedText, handlers, terms, repair, cancelled)

    /** Only pass trusted local handlers. Index on failure is zero-based. */
    fun execute(original: String, selectedText: String? = null,
                handlers: Map<Intent, LocalHandler>, cancelled: () -> Boolean = { false }): Execution {
        return run(original, selectedText, handlers, null, null, cancelled)
    }

    private fun run(original: String, selectedText: String?, handlers: Map<Intent, LocalHandler>,
                    constraints: Map<Int, Terms>?, repair: Repair?, cancelled: () -> Boolean): Execution {
        if (cancelled()) return Execution.Stopped(Stop.CANCELLED, 0)
        val steps = plan(original)
        val first = steps.firstOrNull() ?: return Execution.Stopped(Stop.UNSUPPORTED, 0)
        val terms = constraints?.mapValues { (_, t) -> Terms(t.required.toList(), t.forbidden.toList()) }
        if (terms != null) for ((index, rule) in terms) {
            if (index !in steps.indices || steps[index].intent == Intent.CALCULATION ||
                rule.required.size + rule.forbidden.size > 16 ||
                (rule.required + rule.forbidden).any { !validText(it) || it.encodeToByteArray().size > 128 })
                return Execution.Stopped(Stop.INVALID_INPUT, 0)
        }
        if (first.input == Input.SELECTED_TEXT && (selectedText == null || !validText(selectedText)))
            return Execution.Stopped(Stop.INVALID_INPUT, 0)
        val local = handlers.toMap()
        for ((i, step) in steps.withIndex())
            if (step.intent != Intent.CALCULATION && local[step.intent] == null)
                return Execution.Stopped(Stop.UNAVAILABLE, i)
        var previous: String? = null
        for ((i, step) in steps.withIndex()) {
            if (cancelled()) return Execution.Stopped(Stop.CANCELLED, i)
            val value = if (step.intent == Intent.CALCULATION) {
                val task = arithmetic(normalizedQuery(step.instruction)) ?: return Execution.Stopped(Stop.UNSUPPORTED, i)
                val answer = Godai.resolve(task, setOf(Godai.Tool.INSTRUCTIONS))
                if (answer.status != Godai.Status.OK || answer.evidence != Godai.Evidence.CALCULATED)
                    return Execution.Stopped(Stop.FAILED, i)
                answer.text
            } else {
                val input = when (step.input) {
                    Input.PREVIOUS -> previous
                    Input.SELECTED_TEXT -> selectedText
                    Input.INSTRUCTION -> null
                }
                try {
                    val candidate = local[step.intent]?.run(step, input)
                    if (cancelled()) return Execution.Stopped(Stop.CANCELLED, i)
                    val problem = if (terms != null && candidate != null && validText(candidate))
                        issue(step, input, candidate, terms[i]) else null
                    if (problem == null) candidate else {
                        if (repair == null) return Execution.Stopped(Stop.FAILED, i)
                        val revised = repair.run(step, input, problem)
                        if (cancelled()) return Execution.Stopped(Stop.CANCELLED, i)
                        if (revised == null || !validText(revised) || issue(step, input, revised, terms?.get(i)) != null)
                            return Execution.Stopped(Stop.FAILED, i)
                        revised
                    }
                }
                catch (_: java.util.concurrent.CancellationException) { return Execution.Stopped(Stop.CANCELLED, i) }
                catch (_: InterruptedException) {
                    Thread.currentThread().interrupt()
                    return Execution.Stopped(Stop.CANCELLED, i)
                }
                catch (_: Exception) { return Execution.Stopped(Stop.FAILED, i) }
            }
            if (cancelled()) return Execution.Stopped(Stop.CANCELLED, i)
            if (value == null || !validText(value)) return Execution.Stopped(Stop.FAILED, i)
            previous = value
        }
        return Execution.Completed(previous ?: return Execution.Stopped(Stop.FAILED, 0))
    }

    private val separator = Regex("""(?: *[.;!?,] +(?:(?:und|and) +)?| +(?:und|and) +)(?:dann|danach|anschließend|anschliessend|then|next|after that) +| *,? +(?:und|and) +| *; *""")
    private val excluded = Regex("""[“”„«»‘’‚‹›「」"'{}()\[\]:#~\x60]|(?:^| )(?:oder|or|nicht|kein|keine|keinen|not|never|before|bevor|zuvor|statt|instead)(?:[ .,!?;]|$)| (?:und|and|dann|then)[.!?]*$""")

    private fun sequence(query: String): List<Intent> {
        if (excluded.containsMatchIn(query)) return emptyList()
        val parts = separator.split(query)
        if (parts.size !in 2..4) return emptyList()
        val leads = listOf("first, ", "first ", "zuerst ", "zunächst ")
        return parts.mapIndexed { index, part ->
            var task = part.trim { it in " ,.!?" }
            if (index == 0) task = task.removePrefix(leads.firstOrNull { task.startsWith(it) } ?: "")
            task = normalizedQuery(task)
            when {
                index == 0 && task == "summarize" -> Intent.SUMMARY
                index == 0 && task == "translate" -> Intent.TRANSLATION
                arithmetic(task) != null -> Intent.CALCULATION
                else -> freeIntent(task)
            }
        }.takeUnless { Intent.UNKNOWN in it } ?: emptyList()
    }

    private val cues = listOf(
        Intent.EXPLANATION to listOf("erkläre ", "erklär ", "erkläre: ", "kannst du mir erklären,", "kannst du mir erklären ", "wie funktioniert ", "wie funktionieren ", "warum ", "was bedeutet ", "explain ", "explain: ", "how does ", "how do ", "why ", "what does "),
        Intent.CREATIVE to listOf("schreib ", "schreibe ", "verfasse ", "entwirf ", "erfinde ", "hilf mir beim schreiben ", "gib mir ideen ", "write ", "draft ", "compose ", "invent ", "help me write ", "give me ideas ", "brainstorm "),
        Intent.SUMMARY to listOf("fasse zusammen ", "fasse kurz zusammen ", "zusammenfassung: ", "summarize ", "summarize: ", "summarise ", "give me a summary of "),
        Intent.TRANSLATION to listOf("übersetze ", "übersetze: ", "uebersetze ", "translate ", "translate: "),
        Intent.CALCULATION to listOf("berechne ", "rechne ", "calculate ", "compute "),
    )

    private val negations = setOf("nicht", "kein", "keine", "keinen", "not")

    private fun freeIntent(query: String): Intent {
        val requests = listOf("could you please ", "can you please ", "could you ", "can you ")
        val task = query.removePrefix(requests.firstOrNull { query.startsWith(it) } ?: "")
        val words = task.split(' ').map { word -> word.trim { it in "?!.,:;" } }
        if (words.any { it in negations }) return Intent.UNKNOWN
        val last = words.last()
        if (task.startsWith("fasse ") && (last == "zusammen" || task.contains(" zusammen:")))
            return Intent.SUMMARY
        if (task.startsWith("kannst du ") || task.startsWith("könntest du ")) {
            when (last) {
                "schreiben", "entwerfen", "verfassen" -> return Intent.CREATIVE
                "erklären" -> return Intent.EXPLANATION
                "zusammenfassen" -> return Intent.SUMMARY
                "übersetzen" -> return Intent.TRANSLATION
                "berechnen" -> return Intent.CALCULATION
            }
        }
        return cues.firstOrNull { (_, starts) -> starts.any { task.startsWith(it) } }?.first ?: Intent.UNKNOWN
    }

    private fun normalizedQuery(text: String): String {
        val normalized = text.trim { it.isWhitespace() || it == '\u0085' }.replace(spaces, " ").lowercase()
        val intro = polite.firstOrNull { normalized.startsWith(it) }
        return if (intro == null) normalized else normalized.removePrefix(intro)
    }

    private val factStarts = listOf(
        "hauptstadt ", "nenne die hauptstadt ", "nenne nur die hauptstadt ",
        "wie heißt die hauptstadt ", "was ist die hauptstadt ",
        "what is the capital of ", "capital of ",
        "wie lautet das chemische symbol für ", "elementsymbol von ",
        "what is the chemical symbol for ", "element symbol for ",
        "wie viele seiten hat ein ", "how many sides does a ",
        "wie heißt der rote planet", "welcher planet ist nummer ",
        "welcher planet ist der sonne am nächsten", "welcher planet wird der rote planet genannt",
        "what is the red planet", "which planet is number ", "which planet is called the red planet",
        "which planet is closest to the sun", "which planet is nearest to the sun"
    )
    private val spaces = Regex("""[\s\p{Z}\u0085]+""")
    private val polite = listOf(
        "kannst du mir bitte sagen, ",
        "kannst du mir sagen, ",
        "sag mir bitte, ",
        "could you please tell me ",
        "could you tell me ",
        "can you tell me ",
        "please ",
        "bitte "
    )
    private val german = listOf(
        "was ist ",
        "wie viel ist ",
        "wieviel ist ",
        "was ergibt ",
        "wie viel ergibt ",
        "berechne ",
        "rechne "
    )
    private val english = listOf(
        "what is ",
        "what's ",
        "what’s ",
        "how much is ",
        "calculate ",
        "work out "
    )
    private val aliases = listOf(
        "was ist die hauptstadt " to "wie heißt die hauptstadt ",
        "wie heisst " to "wie heißt ",
        "wie lautet die hauptstadt " to "wie heißt die hauptstadt ",
        "welche stadt ist die hauptstadt von " to "hauptstadt von ",
        "nenne mir die hauptstadt " to "hauptstadt ",
        "what's the capital of " to "capital of ",
        "what’s the capital of " to "capital of ",
        "which city is the capital of " to "capital of ",
        "tell me the capital of " to "capital of ",
        "the capital of " to "capital of ",
        "was ist das chemische symbol für " to "elementsymbol von ",
        "wie ist das chemische symbol für " to "elementsymbol von ",
        "welches chemische symbol hat " to "elementsymbol von ",
        "chemisches symbol für " to "elementsymbol von ",
        "what's the chemical symbol for " to "element symbol for ",
        "chemical symbol for " to "element symbol for ",
        "the chemical symbol for " to "element symbol for ",
        "wieviele seiten hat ein " to "wie viele seiten hat ein ",
        "wie viele seiten hat das " to "wie viele seiten hat ein ",
        "how many sides does the " to "how many sides does a ",
        "was ist der rote planet" to "wie heißt der rote planet",
        "welcher planet ist der rote planet" to "wie heißt der rote planet",
        "welcher planet ist am nächsten an der sonne" to "welcher planet ist der sonne am nächsten",
        "which planet is the red planet" to "what is the red planet",
        "which planet is known as the red planet" to "what is the red planet",
        "what planet is closest to the sun" to "which planet is closest to the sun"
    )

    // Match the entire expression. RC.1 validates operands and performs the calculation.
    private val deMath = Regex("""([0-9]{1,9})( mal | multipliziert mit | geteilt durch | *[×*/÷] *)([0-9]{1,9})""")
    private val enMath = Regex("""([0-9]{1,9})( times | multiplied by | divided by | *[×*/÷] *)([0-9]{1,9})""")
    private fun arithmetic(query: String): String? {
        val prefix = (german + english).firstOrNull { query.startsWith(it) } ?: return null
        val de = prefix in german
        val body = query.removePrefix(prefix)
        val expression = if (body.endsWith("?") || body.endsWith(".")) body.dropLast(1) else body
        val match = (if (de) deMath else enMath).matchEntire(expression) ?: return null
        val (lhs, op, rhs) = match.destructured
        val divide = op.trim() in listOf("/", "÷", "geteilt durch", "divided by")
        if (de) return "Was ist " + lhs + (if (divide) " geteilt durch " else " mal ") + rhs + "? Nur die Zahl."
        return "What is " + lhs + (if (divide) " divided by " else " times ") + rhs + "? Number only."
    }

    private val rules = setOf(Godai.Tool.INSTRUCTIONS, Godai.Tool.COMPARE,
                              Godai.Tool.CATEGORIES, Godai.Tool.QUANTITY)

    fun route(original: String): Decision {
        val text = original.trim { it.isWhitespace() || it == '\u0085' }
        if (text.startsWith("#")) return Decision.Command(original)
        if (original.length > 2048 || original.encodeToByteArray().size > 2048)
            return Decision.Abstain(Godai.Status.INPUT_LIMIT, Godai.Evidence.NONE)
        if (text.isEmpty() || '\u0000' in original)
            return Decision.Abstain(Godai.Status.INVALID_INPUT, Godai.Evidence.NONE)
        var query = normalizedQuery(text)
        // Preserve the full subject, including qualifiers, for strict lookup.
        val indirect = listOf(Triple("was die hauptstadt von ", " ist?", "hauptstadt von "),
                              Triple("wie die hauptstadt von ", " heißt?", "hauptstadt von "),
                              Triple("wie die hauptstadt von ", " heisst?", "hauptstadt von "),
                              Triple("what the capital of ", " is?", "capital of "))
        for ((start, end, target) in indirect) {
            if (!query.startsWith(start) || !query.endsWith(end)) continue
            query = target + query.removePrefix(start).removeSuffix(end) + "?"
            break
        }
        val alias = aliases.firstOrNull { query.startsWith(it.first) }
        val question = if (alias == null) query else alias.second + query.removePrefix(alias.first)
        val strict = indirect.any { query.startsWith(it.first) } || factStarts.any { question.startsWith(it) }
        val hit = Godai.ground(question)
        if (strict || hit.status != Godai.Status.NO_MATCH || hit.evidence == Godai.Evidence.CONTRADICTION) {
            if (hit.status != Godai.Status.OK || hit.evidence != Godai.Evidence.REFERENCE ||
                hit.text.isEmpty() || hit.source.isEmpty() || hit.revision.isEmpty())
                return Decision.Abstain(hit.status, hit.evidence)
            return Decision.Fact(hit)
        }

        val task = arithmetic(query) ?: text
        val result = Godai.resolve(task, rules)
        if (result.status == Godai.Status.NO_MATCH && result.evidence == Godai.Evidence.NONE)
            return Decision.Standard(original)
        if (result.status != Godai.Status.OK || result.text.isEmpty() ||
            (result.evidence != Godai.Evidence.DERIVED && result.evidence != Godai.Evidence.CALCULATED))
            return Decision.Abstain(result.status, result.evidence)
        return Decision.Rule(result)
    }
}
