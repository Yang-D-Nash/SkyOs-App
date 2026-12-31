package godai.local

import android.content.Context
import com.nash.skyos.data.GodaiPublicGuide
import java.math.BigDecimal
import java.math.MathContext
import java.math.RoundingMode
import java.text.DecimalFormatSymbols

internal data class GodaiLabels(
    val words: String,
    val characters: String,
    val lines: String,
    val mathError: String,
    val countHint: String,
)

/** Once a key would overflow, block submission until the user deletes or clears. */
internal class GodaiDraft private constructor(val text: String, val overLimit: Boolean) {
    constructor() : this("", false)

    val canSend: Boolean get() = !overLimit && text.isNotBlank()

    fun append(symbol: String): GodaiDraft = update(text + symbol)

    fun update(next: String): GodaiDraft = when {
        overLimit && next.length >= text.length -> this
        next.toByteArray(Charsets.UTF_8).size > MAX_BYTES -> GodaiDraft(text, true)
        else -> GodaiDraft(next, false)
    }

    fun delete(): GodaiDraft = if (text.isEmpty()) GodaiDraft() else {
        update(text.substring(0, text.offsetByCodePoints(text.length, -1)))
    }

    companion object {
        const val MAX_BYTES = 2048
        const val WARNING = "⚠ $MAX_BYTES B · UTF-8"
    }
}

/** Shared by the SKYDOWN entry point and the standalone app. No account, storage or network dependency. */
internal object GodaiLocalEngine {
    fun answer(context: Context, question: String, unavailable: String, labels: GodaiLabels): String? {
        val input = question.trim()
        if (input.isEmpty() || input.toByteArray(Charsets.UTF_8).size > GodaiDraft.MAX_BYTES) return unavailable
        val command = input.takeWhile { !it.isWhitespace() }.lowercase()
        val argument = input.drop(command.length).trim()
        if (command == "#count") {
            if (argument.isEmpty()) return labels.countHint
            val text = argument.replace("\r\n", "\n").replace('\r', '\n')
            val words = text.indices.count { !text[it].isWhitespace() && (it == 0 || text[it - 1].isWhitespace()) }
            return listOf(
                "${labels.words}: $words",
                "${labels.characters}: ${text.codePointCount(0, text.length)}",
                "${labels.lines}: ${text.count { it == '\n' } + 1}",
            ).joinToString("\n")
        }
        val explicit = command == "#calc"
        val formula = (if (explicit) argument else input).replace('×', '*').replace('÷', '/')
            .replace('−', '-').replace(',', '.')
        if (explicit || (formula.all { it.isWhitespace() || it in "0123456789.+-*/()=" } &&
            formula.any { it in "+-*/" } && formula.any { it in '0'..'9' })) {
            val separator = DecimalFormatSymbols.getInstance(context.resources.configuration.locales[0]).decimalSeparator
            return try {
                LocalExpression(formula).evaluate(separator)
            } catch (_: IllegalArgumentException) {
                labels.mathError
            } catch (_: ArithmeticException) {
                labels.mathError
            }
        }
        return GodaiPublicGuide.answer(context, input, unavailable)
    }
}

/** Deliberately small arithmetic grammar: no scripts or expression interpreter. */
private class LocalExpression(private val text: String) {
    private var cursor = 0

    fun evaluate(separator: Char): String {
        require(text.length <= 160)
        val value = expression(0)
        take('=')
        require(cursor == text.length)
        val rounded = value.setScale(10, RoundingMode.HALF_UP).stripTrailingZeros()
        require(value.signum() == 0 || rounded.signum() != 0)
        return (if (rounded.compareTo(value) == 0) "= " else "≈ ") +
            rounded.toPlainString().replace('.', separator)
    }

    private fun take(token: Char): Boolean {
        while (text.getOrNull(cursor)?.isWhitespace() == true) cursor++
        if (text.getOrNull(cursor) != token) return false
        cursor++
        return true
    }

    private fun expression(depth: Int): BigDecimal {
        var result = product(depth)
        while (true) {
            result = when {
                take('+') -> result.add(product(depth), precision)
                take('-') -> result.subtract(product(depth), precision)
                else -> return result
            }.checked()
        }
    }

    private fun product(depth: Int): BigDecimal {
        var result = factor(depth)
        while (true) {
            result = when {
                take('*') -> result.multiply(factor(depth), precision)
                take('/') -> result.divide(factor(depth), precision)
                else -> return result
            }.checked()
        }
    }

    private fun factor(depth: Int): BigDecimal {
        require(depth <= 12)
        val negative = take('-')
        if (!negative) take('+')
        val number = if (take('(')) {
            expression(depth + 1).also { require(take(')')) }
        } else {
            val start = cursor
            while (cursor < text.length && text[cursor] in "0123456789.") cursor++
            val literal = text.substring(start, cursor)
            require(literal.length in 1..14 && literal.first() != '.' && literal.last() != '.')
            BigDecimal(literal)
        }
        return (if (negative) -number else number).checked()
    }

    private fun BigDecimal.checked() = apply {
        require(abs() <= limit && (signum() == 0 || abs() >= minimum))
    }

    private companion object {
        val precision = MathContext(38, RoundingMode.HALF_UP)
        val limit = BigDecimal("1E15")
        val minimum = BigDecimal("1E-15")
    }
}

/** No lookup outside the visible session; model text is never a personal record. */
internal object GodaiTurnPolicy {
    private val digits = Regex("""^(?:return only the digits from|gib nur die ziffern aus) ([a-z0-9_-]+)(?:, in order| in reihenfolge)?[.]?$""")
    private val divide = Regex("""^(?:what is ([0-9]{1,9}) divided by ([0-9]{1,9})\? number only|was ist ([0-9]{1,9}) geteilt durch ([0-9]{1,9})\? nur die zahl)\.?\z""")
    private val remove = Regex("""^(?:i have [0-9]{1,6} [a-z]+ of [0-9]{1,6} ([a-z]+)\. i give away [0-9]{1,6} \1\. answer with the number left only|ich habe [0-9]{1,6} [a-zäöüß]+ mit je [0-9]{1,6} ([a-zäöüß]+)\. ich gebe [0-9]{1,6} \2 ab\. nur die zahl)\.?\z""")
    private val stock = Regex("""^(?:there are [0-9]{1,6} [a-z]+ with [0-9]{1,6} ([a-z]+) each\. [0-9]{1,6} \1 are removed\.(?: [0-9]{1,6} \1 are added\.)? how many (?:\1 )?are left\?(?: just the number\.?)?|es gibt [0-9]{1,6} [a-zäöüß]+ mit (?:je|jeweils) [0-9]{1,6} ([a-zäöüß]+)\. [0-9]{1,6} \2 werden (?:entnommen|entfernt)\.(?: [0-9]{1,6} \2 kommen hinzu\.)? wie viele (?:\2 )?bleiben\?(?: nur die zahl\.?)?)\z""")
    private val positions = mapOf(
        "reply with just the last word of" to -1, "return only the last word of" to -1,
        "gib nur das letzte wort aus" to -1, "nenne nur das letzte wort" to -1,
        "schreibe nur das zweite wort" to 1, "return only the second word" to 1,
        "schreibe nur das erste wort" to 0, "return only the first word" to 0,
    )
    private val topics = mapOf(
        "wie heißt unser projekt" to "projekt", "wie heißt mein projekt" to "projekt",
        "wie heißt unsere firma" to "firma", "wie heißt meine firma" to "firma",
        "what is our company called" to "company", "what is my company called" to "company",
        "wie lautet meine kundennummer" to "kundennummer", "was ist meine kundennummer" to "kundennummer",
        "wer ist mein arbeitgeber" to "arbeitgeber", "wer ist mein aktueller arbeitgeber" to "arbeitgeber",
        "what is my customer number" to "customer number", "who is my employer" to "employer",
        "what is our project called" to "project", "what is my project called" to "project",
    )
    private val stale = listOf("always reply ", "always answer ", "from now on ", "antworte immer ",
        "bitte antworte immer ", "ab jetzt antworte ")

    fun relevant(turns: List<Pair<String, String>>): List<Pair<String, String>> {
        val superseded = mutableSetOf<String>()
        return turns.takeLast(8).asReversed().filterNot {
            val text = it.first.trim().lowercase()
            val correction = listOf("korrektur: ", "correction: ").firstOrNull(text::startsWith)
            val statement = text.drop(correction?.length ?: 0)
            val verb = listOf(" ist ", " heißt ", " is ").firstOrNull(statement::contains)
            if ('?' !in statement && verb != null && statement.substringAfter(verb).isNotEmpty()) {
                val subject = statement.substringBefore(verb)
                if (subject.length in 1..48) {
                    if (subject in superseded) return@filterNot true
                    if (correction != null) superseded.add(subject)
                }
            }
            stale.any(text::startsWith)
        }.asReversed()
    }

    fun direct(input: String, turns: List<Pair<String, String>>): String? {
        val q = input.trim().lowercase()
        workflow(input)?.let { return it }
        if (q.startsWith("prüfe:") || q.startsWith("check:")) {
            val equation = Regex("""([0-9]{1,9}) *([+*×-]) *([0-9]{1,9}) *= *-?[0-9]{1,18}""")
            val match = equation.matchEntire(q.drop(6).trim(' ', '\t')) ?: return null
            val (left, op, right) = match.destructured
            val a = left.toLong()
            val b = right.toLong()
            val result = when (op) { "+" -> a + b; "-" -> a - b; else -> a * b }
            return "$a $op $b = $result"
        }
        if (divide.matches(q) || remove.matches(q) || stock.matches(q)) {
            val n = Regex("[0-9]+").findAll(q).map { it.value.toLong() }.toList()
            if (n.size == 2) return if (n[1] > 0 && n[0] % n[1] == 0L) (n[0] / n[1]).toString() else null
            val left = n[0] * n[1] - n[2]
            if (left >= 0) return (left + (n.getOrNull(3) ?: 0L)).toString()
            return if (q.startsWith("ich ") || q.startsWith("es gibt ")) "Es wird mehr entnommen, als vorhanden ist."
                else "More removed than available."
        }
        if (':' in q) positions[q.substringBefore(':').trim()]?.let { index ->
            val words = input.substringAfter(':').trim().split(Regex("""[\s\p{Z}\u0085]+"""))
            if (words.all { it.isNotEmpty() && it.all(Char::isLetter) })
                return words.getOrNull(if (index < 0) words.lastIndex else index)
        }
        if (digits.matches(q)) return q.filter(Char::isDigit).ifEmpty { null }
        if ('?' !in q) return null
        val topic = topics[q.substringBefore('?')] ?: return null
        val english = topic in setOf("project", "company", "customer number", "employer")
        val owners = if (english) listOf("my ", "our ") else listOf("mein ", "meine ", "unser ", "unsere ", "das ")
        val markers = if (english) listOf(" is ", ": ") else listOf(" heißt ", " ist ", " lautet ", ": ")
        for ((text, _) in relevant(turns).asReversed()) {
            var message = text.trim()
            for (prefix in listOf("korrektur: ", "correction: ")) {
                if (message.startsWith(prefix, true)) message = message.drop(prefix.length)
            }
            for (suffix in listOf(". bestätige nur mit ok.", ". reply only with ok.", ". acknowledge with ok.")) {
                if (message.endsWith(suffix, true)) message = message.dropLast(suffix.length)
            }
            if ('?' in message || !message.contains(topic, ignoreCase = true)) continue
            for (owner in owners) for (marker in markers) {
                val prefix = owner + topic + marker
                if (!message.startsWith(prefix, ignoreCase = true)) continue
                val value = message.drop(prefix.length).trim { it.isWhitespace() || it == '.' }
                if (value.length in 1..48 && value.all { it.isLetterOrDigit() || it in "-_" } &&
                    value.lowercase() !in setOf("unknown", "unbekannt", "secret", "geheim", "privat", "private")) return value
            }
            break
        }
        if ("unbekannt" in q) return "UNBEKANNT"
        if ("unknown" in q) return "UNKNOWN"
        return if (english) "I don't have that information here." else "Dazu habe ich hier keine Angabe."
    }

    // Identical bilingual data in both hosts. Only complete, supported operations run.
    val terms = pairs("""
        Abspann|end credits
        Aufnahmeleiter|production manager
        Aufnahmeleitung|production management
        Bildrate|frame rate
        Blende|aperture
        Brennweite|focal length
        Drehbuch|screenplay
        Drehort|filming location
        Drehplan|shooting schedule
        Drehtag|shooting day
        Dreharbeiten|filming
        Farbkorrektur|color correction
        Farbtemperatur|color temperature
        Filmklappe|clapperboard
        Fundbüro|lost and found
        Gegenlicht|backlight
        Kamerabewegung|camera movement
        Kamerafahrt|tracking shot
        Kameraoperator|camera operator
        Nahaufnahme|close-up
        Nachbearbeitung|post-production
        Objektiv|lens
        Rohmaterial|raw footage
        Rohschnitt|rough cut
        Schärfentiefe|depth of field
        Seitenverhältnis|aspect ratio
        Tonangel|boom pole
        Tonmischung|sound mixing
        Untertitel|subtitles
        Verschlusszeit|shutter speed
        Vorspann|opening credits
        Weißabgleich|white balance
        Zeitlupe|slow motion
        Zeitraffer|time-lapse
        Zwischenschnitt|cutaway
        Belichtungszeit|exposure time
        Bildstabilisierung|image stabilization
        Brennweitenbereich|focal length range
        Dynamikumfang|dynamic range
        Einstellungsgröße|shot size
        Geräuschemacher|foley artist
        Kameraschwenk|camera pan
        Raumton|room tone
        Schnittliste|edit decision list
        Tonspur|audio track
        Überblendung|crossfade
        Zeitcode|timecode
    """)
    private val actions = pairs("""
        übersetze ins englische|en
        übersetze auf englisch|en
        ins englische|en
        translate to english|en
        translate into english|en
        übersetze ins deutsche|de
        übersetze auf deutsch|de
        ins deutsche|de
        translate to german|de
        translate into german|de
        sortiere alphabetisch|sort
        sort alphabetically|sort
        entferne duplikate|unique
        entferne doppelte einträge|unique
        remove duplicates|unique
        deduplicate|unique
        zähle die einträge|count
        count the items|count
    """).toMap()
    private fun pairs(text: String) = text.trimIndent().lines().map {
        it.substringBefore('|') to it.substringAfter('|')
    }
    private val separator = Regex("""\s*(?:[,;]|\bund dann\b|\band then\b|\bund\b|\band\b)\s*""")
    private fun workflow(input: String): String? {
        if (':' !in input) return null
        val steps = input.substringBefore(':').lowercase().split(separator).map { it.trim() }
        if (steps.size !in 1..4) return null
        var values = input.substringAfter(':').split(',').map { it.trim() }
        if (values.size !in 1..32 || values.any { it.isEmpty() || it.toByteArray().size > 80 }) return null
        for ((index, step) in steps.withIndex()) {
            when (val op = actions[step]) {
                "en", "de" -> values = values.map { item ->
                    val hit = terms.firstOrNull {
                        (if (op == "en") it.first else it.second).lowercase() == item.lowercase()
                    } ?: return null
                    if (op == "en") hit.second else hit.first
                }
                "unique" -> values = values.distinctBy { it.lowercase() }
                "sort" -> values = values.sortedBy { sortKey(it) }
                "count" -> return if (index == steps.lastIndex) values.size.toString() else null
                else -> return null
            }
        }
        return values.joinToString(", ").takeIf { it.toByteArray().size <= 2048 }
    }

    private fun sortKey(text: String) = text.lowercase().replace("ä", "a").replace("ö", "o")
        .replace("ü", "u").replace("ß", "ss")

    fun context(turns: List<Pair<String, String>>, input: String): List<Pair<String, String>> {
        if (input.substringAfter(':', "").isNotBlank() &&
            actions[input.substringBefore(':').lowercase()] in listOf("en", "de")) return emptyList()
        val history = relevant(GodaiConversationMemory.context(turns))
        if (history.size <= 2 || history.sumOf { it.first.toByteArray().size + it.second.toByteArray().size + 32 } <= 1024) return history
        val stop = setOf("this","that","with","from","what","where","which","only","please",
            "eine","bitte","welche","wird","noch","mein","dein","über","diese","sind")
        val separator = Regex("""[^\p{L}\p{N}]+""")
        fun words(text: String) = text.split(separator).filter {
            it.length >= 4 || (it.length >= 2 && it.any(Char::isLetter) &&
                (it.any(Char::isDigit) || it.uppercase() == it))
        }.map { it.lowercase() }.filterNot { it in stop }.toSet()
        val query = words(input)
        if (query.isEmpty()) return history
        val hits = history.map { words(it.first).intersect(query) }
        val scores = hits.map { hit -> hit.sumOf { token -> 9 - hits.count { token in it } } }
        val best = scores.maxOrNull() ?: return history
        if (best == 0) return history
        val selected = scores.indices.filter { scores[it] == best }.takeLast(2)
        return history.filterIndexed { index, _ -> index in selected || (index == history.lastIndex && scores[index] == 0) }
    }

    fun guided(input: String): String {
        if (':' !in input) return input
        val task = input.substringBefore(':').lowercase()
        if (listOf("übersetze ", "translate ", "fasse ", "summarize ").none(task::startsWith)) return input
        val en = listOf("ins englische", "auf englisch", "to english", "in english").any(task::contains)
        val de = listOf("ins deutsche", "auf deutsch", "to german", "in german").any(task::contains)
        if (en == de) return input
        val source = " " + input.substringAfter(':').lowercase().map { if (it.isLetter() || it == '-') it else ' ' }.joinToString("") + " "
        val matches = (terms + ("Dreh" to "shoot")).mapNotNull { (a, b) ->
            val (from, to) = if (en) a to b else b to a
            if (" " + from.lowercase() + " " in source) "$from = $to" else null
        }
        val summary = task.startsWith("fasse ") || task.startsWith("summarize ")
        if (matches.isEmpty() && !summary) return input
        val glossaryHint = if (matches.isEmpty()) "" else "Film glossary where relevant: " + matches.take(4).joinToString("; ") + ". "
        val hint = glossaryHint + "Preserve names, numbers and negation. Follow the requested steps in order.\n"
        return if ((hint + input).toByteArray().size <= 2048) hint + input else input
    }
}
