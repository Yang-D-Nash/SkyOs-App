package godai.local

import android.content.Context
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.channels.Channel
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

/** Narrow checks for explicit requests; no transcript or model state. */
internal class GodaiReview(input: String) {
    private val action = input.substringBefore(':').trim().lowercase()
    private val german = action.startsWith("übersetze") || action.startsWith("ins ")
    private val target = when (action) {
        "übersetze ins englische", "übersetze auf englisch", "ins englische", "translate to english", "translate into english" -> "English"
        "übersetze ins deutsche", "übersetze auf deutsch", "ins deutsche", "translate to german", "translate into german" -> "German"
        else -> ""
    }
    val source = if (target.isEmpty()) "" else input.substringAfter(':', "").trim()
    val clarification = when {
        action == "translate" || action == "übersetze" ->
            if (german) "In welche Sprache soll ich übersetzen?" else "Which language should I translate into?"
        target.isNotEmpty() && source.isEmpty() ->
            if (german) "Welchen Text soll ich übersetzen?" else "What text should I translate?"
        target.isEmpty() -> conflict(input)
        else -> null
    }

    private fun conflict(input: String): String? {
        val seen = mutableMapOf<String, String>()
        for (row in input.lowercase().split(';', '\n')) {
            val pair = row.split(':').map { it.trim() }
            if (pair.size != 2 || pair[1].isEmpty()) continue
            val key = pair[0]
            val de = key in listOf("drehort", "treffpunkt", "zimmer")
            if (!de && key !in listOf("filming location", "meeting point", "room")) continue
            val old = seen.put(key, pair[1])
            if (old != null && old != pair[1]) {
                return if (de) "Für „$key“ stehen hier unterschiedliche Angaben. Welche gilt?"
                else "There are different values for “$key”. Which one applies?"
            }
        }
        return null
    }

    fun suspect(output: String): Boolean {
        if (source.isEmpty()) return false
        fun words(text: String) = text.lowercase().split(Regex("""[^\p{L}\p{N}]+""")).filter(String::isNotEmpty)
        val a = words(source)
        val b = words(output)
        if (b.isEmpty() || (a.size >= 4 && b.size <= 2)) return true
        if (output.startsWith("A: ", true) && !source.startsWith("A: ", true)) return true
        if (a.size >= 3 && b.size <= 3) {
            if (anchors.any { words(it) == b }) return true
            if (a.size >= 5 && b.first() == "not" && anchors.isNotEmpty()) return true
        }
        val negatives = setOf("not","no","never","nicht","nie","kein","keine","keinen","keinem","keiner","keines")
        fun negative(text: String, tokens: List<String>) = tokens.any(negatives::contains) ||
            text.lowercase().contains("n't") || text.lowercase().contains("n’t")
        if (negative(source, a) != negative(output, b) &&
            listOf(source, output).none { it.lowercase().contains("instead of") }) return true
        fun numbers(text: String) = Regex("""\p{N}+""").findAll(text).map { it.value }.sorted().toList()
        val x = numbers(source)
        val y = numbers(output)
        fun clock(words: List<String>) = words.zipWithNext().mapNotNull { (word, marker) ->
            val hour = word.toIntOrNull() ?: return@mapNotNull null
            if (hour !in 1..12 || marker !in listOf("am","pm")) null
            else (hour % 12 + if (marker == "pm") 12 else 0).toString()
        }
        if (x.size == 1 && y.size == 1) {
            if ("uhr" in b && clock(a).isNotEmpty()) return clock(a) != y
            if ("uhr" in a && clock(b).isNotEmpty()) return clock(b) != x
        }
        return x != y
    }

    private val anchors: List<String> get() {
        val text = " " + source.lowercase().replace(Regex("""[^\p{L}-]+"""), " ") + " "
        val glossary = GodaiTurnPolicy.terms.toMutableList()
        if (target == "German" && listOf(" the shoot ", " a shoot ", " our shoot ").any(text::contains)) {
            glossary.add("Dreh" to "shoot")
        }
        if (target == "German" && listOf(" did not book ", " booked ").any(text::contains)) {
            glossary.add("gebucht" to if (" booked " in text) "booked" else "book")
        }
        return glossary.mapNotNull { (de, en) ->
            val (key, value) = if (target == "English") de to en else en to de
            if (" " + key.lowercase() + " " in text) value else null
        }
    }
    fun acceptsRepair(text: String) = !suspect(text) && anchors.all { it.lowercase() in text.lowercase() }

    val retry: String? get() {
        val terms = anchors
        val hint = if (terms.isEmpty()) "" else "Use: " + terms.joinToString(", ") + ". "
        val prompt = "Render every sentence into $target. " + hint + "Return the full translation only, not keywords. Keep all quantities and negations. Source:\n" + source
        return prompt.takeIf { source.isNotEmpty() && it.toByteArray().size <= 2048 }
    }
    val composed: String? get() {
        if (target != "German" || !source.endsWith('.')) return null
        val text = source.dropLast(1).lowercase()
        val subjects = mapOf("we need " to "Wir brauchen", "i need " to "Ich brauche",
            "we have " to "Wir haben", "i have " to "Ich habe")
        val (prefix, subject) = subjects.entries.firstOrNull { text.startsWith(it.key) } ?: return null
        var rest = text.drop(prefix.length)
        val article = listOf("a ", "an ", "the ").firstOrNull(rest::startsWith) ?: return null
        rest = rest.drop(article.length)
        val adjective = if (rest.startsWith("new ")) "neu" else ""
        if (adjective.isNotEmpty()) rest = rest.drop(4)
        val noun = GodaiTurnPolicy.terms.firstOrNull { it.second == rest }?.first ?: return null
        val definite = article == "the "
        val (det, ending) = when (noun) {
            "Kameraschwenk", "Rohschnitt", "Zwischenschnitt", "Drehort", "Drehplan", "Drehtag", "Zeitcode" ->
                (if (definite) "den" else "einen") to "en"
            "Tonspur", "Nahaufnahme", "Filmklappe", "Kamerafahrt", "Tonangel", "Farbkorrektur", "Überblendung" ->
                (if (definite) "die" else "eine") to "e"
            "Objektiv", "Drehbuch", "Seitenverhältnis" ->
                if (definite) "das" to "e" else "ein" to "es"
            else -> return null
        }
        val modifier = if (adjective.isEmpty()) "" else adjective + ending + " "
        return "$subject $det $modifier$noun."
    }

    fun grammar(input: String, unchanged: String? = null): String? {
        val prefix = "korrigiere die grammatik:"
        if (!input.startsWith(prefix, true)) return null
        val text = input.drop(prefix.length).trim()
        val forms = mapOf("Szene" to "die Szene, die Szenen", "Video" to "das Video, die Videos",
            "Clip" to "der Clip, die Clips", "Bild" to "das Bild, die Bilder",
            "Termin" to "der Termin, die Termine", "Kamera" to "die Kamera, die Kameras")
        val counts = setOf("zwei","drei","vier","fünf","sechs","sieben","acht","neun","zehn")
        val hints = Regex("""\S+""").findAll(text).zipWithNext().mapNotNull { (number, word) ->
            if (number.value.lowercase() !in counts && (number.value.toIntOrNull() ?: 0) !in 2..999) return@mapNotNull null
            val noun = word.value.trimEnd { it in ".,;!?:" }
            forms[noun]?.let { it to (word.range.first until word.range.first + noun.length) }
        }
        val (hint, range) = hints.singleOrNull() ?: return null
        if (unchanged != null) {
            if (unchanged != text) return null
            return text.replaceRange(range, hint.substringAfterLast(' '))
        }
        val prompt = "Korrigiere nur Grammatik und Satzbau. $hint. Behalte Namen, Zahlen und Bedeutung bei. Nur den korrigierten Satz ausgeben:\n" + text
        return prompt.takeIf { it.toByteArray().size <= 2048 }
    }

    fun revision(input: String, previous: List<Pair<String, String>>): String? {
        if (GodaiTurnPolicy.relevant(previous.takeLast(1)).isEmpty()) return null
        val start = previous.last().second.lowercase()
        return when (input.lowercase().trim('.', '!', ' ')) {
            "etwas freundlicher bitte", "freundlicher bitte", "bitte freundlicher", "etwas höflicher bitte" ->
                if (listOf("schick ", "schicke ", "sende ", "gib ", "sag ", "bring ", "prüfe ", "melde ").any(start::startsWith))
                    "Formuliere deine letzte Antwort als höfliche Bitte mit „Könntest du bitte“. Behalte den Inhalt bei. Nur den neuen Text." else null
            "make it warmer", "make it more polite", "more polite please" ->
                if (listOf("send ", "give ", "bring ", "check ", "call ", "tell ", "share ").any(start::startsWith))
                    "Rewrite your previous message as a friendly request starting with Could you please. No explanation." else null
            else -> null
        }
    }

    val uncertain get() = if (german)
        "Ich konnte Vollständigkeit, Zahlen oder Verneinung nicht sicher prüfen. Kannst du den Text in kürzere Sätze teilen?"
        else "I couldn't verify completeness, numbers or negation. Could you split the text into shorter sentences?"
}

/** Each app owns its R class. Keep resource IDs only, never the activity or its account. */
internal class GodaiResponseResources(
    val loading: Int,
    val modelStart: Int,
    val cancelled: Int,
    val modelError: Int,
    val unavailable: Int,
    val words: Int,
    val characters: Int,
    val lines: Int,
    val mathError: Int,
    val countHint: Int,
) {
    fun toolLabels(context: Context) = GodaiLabels(
        context.getString(words),
        context.getString(characters),
        context.getString(lines),
        context.getString(mathError),
        context.getString(countHint),
    )
}

/** Main-thread owner of one transient conversation. Revocation always precedes cancellation. */
internal class GodaiResponder(
    private val strings: GodaiResponseResources,
    private val route: (suspend (String, List<Pair<String, String>>, List<Pair<String, String>>) -> List<Pair<String, String>>)? = null,
) {
    suspend fun prepareChi(context: Context) = GodaiDeviceModel.prepareChi(context.applicationContext)

    var prompt by mutableStateOf<String?>(null)
        private set
    var answer by mutableStateOf("")
        private set
    var busy by mutableStateOf(false)
        private set
    var generative by mutableStateOf(false)
        private set

    var profileName by mutableStateOf("")
        private set

    private var memory = GodaiConversationMemory.Snapshot()
    private var history: List<Pair<String, String>> = emptyList()
        set(value) {
            if (value.isEmpty()) memory = GodaiConversationMemory.Snapshot()
            field = value
        }
    private var generation = 0L
    private var job: Job? = null
    private var onInterrupted: ((String) -> Unit)? = null
    private var cancelled = ""

    fun submit(
        scope: CoroutineScope,
        context: Context,
        lookup: String,
        display: String,
        restore: ((String) -> Unit)? = null,
    ) {
        if (busy || !scope.isActive || lookup.isBlank() || display.isBlank()) return
        if (lookup.toByteArray().size > GodaiDraft.MAX_BYTES || display.toByteArray().size > GodaiDraft.MAX_BYTES) return
        val appContext = context.applicationContext
        val labels = strings.toolLabels(context)
        val unavailable = context.getString(strings.unavailable)
        val starting = context.getString(strings.modelStart)
        val failure = context.getString(strings.modelError)
        cancelled = context.getString(strings.cancelled)

        val owner = ++generation
        val previous = if (lookup == display) history else emptyList()
        history = previous
        val snapshot = memory
        prompt = display
        answer = context.getString(strings.loading)
        profileName = ""
        generative = false
        busy = true
        onInterrupted = restore

        val task = scope.launch(Dispatchers.Main.immediate, start = CoroutineStart.LAZY) {
            try {
                val review = GodaiReview(lookup)
                review.clarification?.let {
                    if (owner == generation) interrupt(it)
                    return@launch
                }
                val composed = review.composed ?: withContext(Dispatchers.Default) {
                    snapshot.checked(lookup, previous.lastOrNull()?.first) ?: snapshot.answer(lookup)
                        ?: GodaiTurnPolicy.direct(lookup, previous)
                }
                composed?.let { sentence ->
                    ensureActive()
                    if (owner == generation) {
                        answer = sentence
                        if (lookup == display) memory = snapshot.advance(lookup)
                        history = if (lookup == display) previous.takeLast(7) + (lookup to sentence) else emptyList()
                    }
                    return@launch
                }
                val local = withContext(Dispatchers.Default) {
                    GodaiLocalEngine.answer(appContext, lookup, unavailable, labels)
                }
                ensureActive()
                if (owner != generation) return@launch
                if (local != null) {
                    history = emptyList()
                    answer = local
                } else if (lookup.trimStart().startsWith('#') || !isSupported(appContext)) {
                    history = emptyList()
                    answer = unavailable
                } else {
                    val check = GodaiReflection.parse(lookup.trim())
                    if (check != null) {
                        if (!check.valid) {
                            if (owner == generation) interrupt(check.hint)
                            return@launch
                        }
                        generative = true
                        answer = starting
                        val result = withContext(Dispatchers.Default) {
                            val first = GodaiDeviceModel.generate(appContext, check.first, emptyList()) { _, _ -> ensureActive() }
                            ensureActive()
                            if (first.isBlank()) return@withContext ""
                            if (check.verdict(first) == null) return@withContext null
                            val second = GodaiDeviceModel.generate(appContext, check.second, emptyList()) { _, _ -> ensureActive() }
                            ensureActive()
                            if (second.isBlank()) "" else check.resolve(first, second)
                        }
                        ensureActive()
                        if (owner == generation) {
                            if (result == null) interrupt(check.unresolved)
                            else if (result.isBlank()) interrupt(failure)
                            else {
                                answer = result
                                if (lookup == display) memory = snapshot.advance(lookup)
                                history = if (lookup == display) previous.takeLast(7) + (lookup to result) else emptyList()
                            }
                        }
                        return@launch
                    }
                    generative = true
                    answer = starting
                    val result = coroutineScope {
                        // Cumulative snapshots: a slow UI must not stall the decoder.
                        val updates = Channel<Pair<String, String>>(Channel.CONFLATED)
                        val renderer = launch(Dispatchers.Main.immediate) {
                            for ((snapshot, tier) in updates) {
                                ensureActive()
                                if (owner == generation && busy) {
                                    profileName = tier
                                    if (review.source.isEmpty() && snapshot.isNotEmpty()) answer = snapshot
                                }
                            }
                        }
                        try {
                            withContext(Dispatchers.Default) {
                                val revision = review.revision(lookup, previous)
                                val grammar = review.grammar(lookup)
                                val instruction = grammar ?: revision ?: lookup
                                val request = GodaiTurnPolicy.guided(instruction)
                                val contextTurns = when {
                                    grammar != null -> emptyList()
                                    revision != null -> previous.takeLast(1)
                                    else -> {
                                        val candidates = snapshot.candidates(lookup)
                                        val preferred = GodaiE5.preferred(appContext, lookup, candidates) { isActive }
                                        ensureActive()
                                        val filtered = snapshot.contextual(previous, lookup, preferred)
                                        if (lookup == display) route?.invoke(lookup, previous, filtered) ?: filtered else filtered
                                    }
                                }
                                val first = GodaiDeviceModel.generate(appContext, request, GodaiTurnPolicy.context(contextTurns, instruction)) { snapshot, tier ->
                                    ensureActive()
                                    updates.trySend(snapshot to tier)
                                }
                                ensureActive()
                                val retry = if (first.isNotBlank() && review.suspect(first)) review.retry else null
                                if (grammar != null) review.grammar(lookup, unchanged = first) ?: first
                                else if (retry == null) first else {
                                    val candidate = GodaiDeviceModel.generate(appContext, retry, emptyList()) { _, _ -> ensureActive() }
                                    if (review.acceptsRepair(candidate)) candidate else first
                                }
                            }
                        } finally {
                            updates.close()
                            renderer.join()
                        }
                    }
                    ensureActive()
                    if (owner == generation) {
                        if (result.isBlank()) interrupt(failure)
                        else if (review.suspect(result)) interrupt(review.uncertain)
                        else {
                            answer = result
                            history = if (lookup == display && result.toByteArray().size <= GodaiDraft.MAX_BYTES) {
                                memory = snapshot.advance(lookup)
                                previous.takeLast(7) + (lookup to result)
                            } else emptyList()
                        }
                    }
                }
            } catch (cancel: CancellationException) {
                if (owner == generation) clear()
                throw cancel
            } catch (_: LinkageError) {
                if (owner == generation) interrupt(failure)
            } catch (_: Exception) {
                // Model errors may contain private input. Only display the localized message.
                if (owner == generation) interrupt(failure)
            } finally {
                if (owner == generation) {
                    job = null
                    onInterrupted = null
                    busy = false
                }
            }
        }
        job = task
        if (!task.start() && owner == generation) clear()
    }

    private fun interrupt(message: String) {
        answer = message
        profileName = ""
        generative = false
        prompt?.let { onInterrupted?.invoke(it) }
        onInterrupted = null
    }

    fun stop() {
        if (!busy) return
        history = emptyList()
        generation++
        job?.cancel()
        job = null
        busy = false
        interrupt(cancelled)
    }

    fun clear() {
        history = emptyList()
        generation++
        job?.cancel()
        job = null
        onInterrupted = null
        prompt = null
        answer = ""
        busy = false
        profileName = ""
        generative = false
    }

    companion object {
        fun isSupported(context: Context): Boolean = try {
            GodaiDeviceModel.isSupported(context.applicationContext)
        } catch (cancel: CancellationException) {
            throw cancel
        } catch (_: LinkageError) {
            false
        } catch (_: Exception) {
            false
        }
    }
}
