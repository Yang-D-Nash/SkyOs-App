package de.skydown.godai.sdk.routing

import de.skydown.godai.sdk.routing.GodaiDialogue.Step as DialogueStep
import de.skydown.godai.sdk.routing.GodaiCoreference.Result as Reference
import de.skydown.godai.sdk.routing.GodaiRouter.Decision

/** One private conversation. begin uses explicit controls. beginSemantic also uses confirmed topic profiles. */
class GodaiTopics {
    enum class Problem { INVALID, DUPLICATE, FULL, UNKNOWN, SELECT }
    sealed class Step {
        class Switched(val name: String) : Step()
        class Blocked(val problem: Problem) : Step()
        class Dialogue(val step: DialogueStep) : Step()
        class EntityResult(val result: Reference) : Step()
        object Closed : Step()
    }
    private class Topic(val name: String) {
        val dialogue = GodaiDialogue()
        var profile: MeaningProfile? = null
        val references = GodaiCoreference()
        fun close() { dialogue.close(); references.close() }
    }

    private val recent = mutableListOf<Topic>()
    private var active: Topic? = null
    private var prompt: GodaiClarifier.Prompt? = null
    private var work: GodaiDialogue.Work? = null
    private var proposal: GodaiEntityGraph.Proposal? = null
    private var choice: GodaiCoreference.Choice? = null
    private var closed = false
    val current: String? @Synchronized get() = active?.name
    val names: List<String> @Synchronized get() = recent.map { it.name }

    private fun interrupt() {
        work?.let { active?.dialogue?.cancel(it) }
        prompt?.let { active?.dialogue?.reply(it, "cancel") }
        work = null
        prompt = null
        proposal = null
        choice = null
    }

    private fun activate(name: String, create: Boolean): Step {
        active = null
        if (name.encodeToByteArray().size > 48 || !Regex("[a-zA-Z0-9ÄÖÜäöüß][a-zA-Z0-9ÄÖÜäöüß -]*").matches(name))
            return Step.Blocked(Problem.INVALID)
        val index = recent.indexOfFirst { it.name.lowercase() == name.lowercase() }
        if (index >= 0) {
            if (create) return Step.Blocked(Problem.DUPLICATE)
            recent.add(0, recent.removeAt(index))
        } else {
            if (!create) return Step.Blocked(Problem.UNKNOWN)
            if (recent.size >= 4) return Step.Blocked(Problem.FULL)
            recent.add(0, Topic(name))
        }
        active = recent.first()
        return Step.Switched(recent.first().name)
    }

    private fun control(raw: String): Step? {
        var text = raw.replace(Regex("""[\s\p{Z}\u0085]+"""), " ").trim()
        if (text.isNotEmpty() && text.last() in ".!?") text = text.dropLast(1).trimEnd()
        val key = text.lowercase()
        if (key in listOf("zurück zu", "back to", "wechsle zu", "switch to")) {
            active = null
            return Step.Blocked(Problem.INVALID)
        }
        if (key in listOf("vorheriges thema", "previous topic")) {
            val index = if (active == null) 0 else 1
            if (index !in recent.indices) { active = null; return Step.Blocked(Problem.UNKNOWN) }
            return activate(recent[index].name, false)
        }
        val prefixes = listOf("neues thema:", "new topic:", "zurück zu ", "back to ", "wechsle zu ", "switch to ")
        val prefix = prefixes.firstOrNull { key.startsWith(it) } ?: return null
        return activate(text.drop(prefix.length).trim(), prefix.endsWith(":"))
    }

    fun begin(text: String, language: GodaiClarifier.Language): Step = start(text, language, false)

    /** Opt in per request. A switch and dispatch of the original request share one lock. */
    fun beginAutomatic(text: String, language: GodaiClarifier.Language): Step = start(text, language, true)

    /** Replaces the profile of an existing topic only after full validation. */
    @Synchronized fun setProfile(name: String, concepts: List<List<String>> = emptyList(),
                                 space: String = "", vector: List<Double> = emptyList()): Boolean {
        if (name.encodeToByteArray().size > 48) return false
        val topic = recent.firstOrNull { it.name.lowercase() == name.lowercase() } ?: return false
        topic.profile = MeaningProfile.create(concepts, space, vector) ?: return false
        return true
    }

    /** The optional query vector must represent this request in the same local model space. */
    fun beginSemantic(text: String, language: GodaiClarifier.Language,
                      space: String = "", vector: List<Double> = emptyList()): Step =
        start(text, language, true, true, space, vector)

    @Synchronized private fun start(text: String, language: GodaiClarifier.Language, automatic: Boolean,
                                    semantic: Boolean = false, space: String = "", vector: List<Double> = emptyList()): Step {
        if (closed) return Step.Closed
        interrupt()
        val decision = GodaiRouter.route(text)
        if (decision is Decision.Standard) {
            control(text)?.let { return it }
            if (automatic) {
                val targets = TopicSignals.matches(text, recent.map { it.name }).toMutableSet()
                if (semantic) {
                    val profiles = recent.mapNotNull { topic -> topic.profile?.let { topic.name to it } }
                    targets.addAll(MeaningProfile.matches(text, profiles, space, vector))
                }
                if (targets.size > 1) { active = null; return Step.Blocked(Problem.SELECT) }
                targets.firstOrNull()?.let { activate(it, false) }
            }
        }
        if (active == null && (decision is Decision.Command || decision is Decision.Abstain))
            return Step.Dialogue(DialogueStep.Terminal(decision))
        val topic = active ?: return Step.Blocked(Problem.SELECT)
        val result = topic.references.route(text)
        if (result is Reference.Graph && result.result is GodaiEntityGraph.Result.Routed)
            return record(topic.dialogue.begin(text, language))
        if (result is Reference.Ask) choice = result.choice
        return Step.EntityResult(result)
    }

    private fun record(step: DialogueStep): Step {
        if (step is DialogueStep.Ready) work = step.work
        if (step is DialogueStep.Ask) prompt = step.prompt
        return Step.Dialogue(step)
    }

    @Synchronized fun reply(item: GodaiClarifier.Prompt, answer: String): Step {
        if (closed) return Step.Closed
        val topic = active
        if (prompt !== item || topic == null) return Step.Dialogue(DialogueStep.Stale)
        prompt = null
        return record(topic.dialogue.reply(item, answer))
    }

    @Synchronized fun finish(item: GodaiDialogue.Work, answer: String? = null): Boolean {
        if (work !== item) return false
        work = null
        return active?.dialogue?.finish(item, answer) ?: false
    }

    @Synchronized fun cancel(item: GodaiDialogue.Work): Boolean {
        if (work !== item) return false
        work = null
        return active?.dialogue?.cancel(item) ?: false
    }

    @Synchronized fun suggest(statement: String): GodaiEntityGraph.Proposal? {
        interrupt()
        proposal = active?.references?.suggest(statement)
        return proposal
    }

    @Synchronized fun confirm(item: GodaiEntityGraph.Proposal): Boolean {
        if (proposal !== item) return false
        proposal = null
        return active?.references?.confirm(item) ?: false
    }

    @Synchronized fun selectEntities(names: List<String>): Boolean {
        interrupt()
        return active?.references?.select(names) ?: false
    }

    @Synchronized fun choose(item: GodaiCoreference.Choice, name: String): Step {
        if (closed) return Step.Closed
        val topic = active
        if (choice !== item || topic == null) return Step.EntityResult(Reference.Stale)
        choice = null
        return Step.EntityResult(topic.references.choose(item, name))
    }

    @Synchronized fun forget(name: String): Boolean {
        if (name.encodeToByteArray().size > 48) return false
        val removed = recent.firstOrNull { it.name.lowercase() == name.lowercase() } ?: return false
        recent.remove(removed)
        if (removed === active) { interrupt(); active = null }
        removed.close()
        return true
    }

    private fun reset() {
        interrupt()
        active = null
        recent.forEach { it.close() }
        recent.clear()
    }
    @Synchronized fun clear() { reset() }
    @Synchronized fun close() { closed = true; reset() }
}

// Whole words only. Two distinct domain terms or a direct focus phrase are required.
private object TopicSignals {
    private val starts = listOf("wie ", "was ", "welche ", "welcher ", "welches ", "kannst du ", "können wir ", "überarbeite ", "ändere ", "verbessere ", "prüfe ", "erkläre ", "how ", "what ", "which ", "can you ", "can we ", "revise ", "change ", "improve ", "check ", "explain ")
    private val focus = listOf("wie läuft ", "wie steht es um ", "was gibt es neues bei ", "was ist mit ", "wie geht es weiter mit ", "weiter mit ", "jetzt zu ", "überarbeite ", "verbessere ", "prüfe ", "how is ", "what about ", "how about ", "what is new with ", "revise ", "improve ", "check ")
    private val articles = listOf("das ", "die ", "den ", "dem ", "der ", "unser ", "unsere ", "unserem ", "unserer ", "the ", "our ")
    val excluded = "nicht kein keine keinen keiner keines ohne statt oder nein not never no without instead or neither weder erwähne erwähnen mention zitiere quote übersetze translate zusammenfassen summarize".split(" ").toSet()
    private val domains = listOf(
        "musik music soundtrack filmmusik".split(" ").toSet() to
            "melodie rhythmus takt akkorde harmonien tonart tempo bpm melody rhythm chords harmony key".split(" ").toSet(),
        "drehbuch script screenplay".split(" ").toSet() to
            "dialog dialoge szene szenen drehbuch figur figuren handlung dialogue scene scenes character characters plot screenplay".split(" ").toSet(),
        "kamera camera".split(" ").toSet() to
            "blende brennweite objektiv belichtung verschlusszeit aperture lens exposure shutter iso".split(" ").toSet(),
        "schnitt editing montage".split(" ").toSet() to
            "schnitt schnitte übergang übergänge timeline rohfassung montageschnitt cuts transition transitions footage roughcut".split(" ").toSet(),
    )

    fun matches(raw: String, names: List<String>): List<String> {
        if (names.isEmpty() || raw.encodeToByteArray().size > 384) return emptyList()
        var text = raw.replace(Regex("""[\s\p{Z}\u0085]+"""), " ").trim().lowercase()
        if (text.isNotEmpty() && text.last() in ".!?") text = text.dropLast(1)
        if (!Regex("[a-z0-9äöüß -]+").matches(text)) return emptyList()
        for (polite in listOf("bitte ", "please ")) text = text.removePrefix(polite)
        val words = text.split(" ").toSet()
        if (words.any { it in excluded }) return emptyList()
        val strong = starts.any { text.startsWith(it) }
        val direct = focus.filter { text.startsWith(it) }.map { text.removePrefix(it) }
        val mentions = mutableSetOf<String>()
        val matches = mutableListOf<String>()
        for (name in names) {
            val key = name.lowercase()
            val domain = domains.firstOrNull { key in it.first }
            val labels = domain?.first ?: setOf(key)
            val hits = domain?.second?.count { it in words } ?: 0
            val named = labels.any { " $it " in " $text " }
            if (named || hits > 0) mentions.add(name)
            val focused = direct.any { phrase ->
                phrase in labels || articles.any { phrase.startsWith(it) && phrase.removePrefix(it) in labels }
            }
            if (focused || (strong && hits >= 2)) matches.add(name)
        }
        if (matches.size == 1 && mentions.size > 1) return emptyList()
        return matches
    }
}

/** Bounded, host-confirmed concepts and an optional normalized topic embedding. */
private class MeaningProfile private constructor(
    val groups: Map<String, Int>, val space: String, val vector: List<Double>
) {
    companion object {
        private val termPattern = Regex("""[\p{L}\p{N}][\p{L}\p{M}\p{N}-]+""")
        private val linePattern = Regex("""[\p{L}\p{M}\p{N} ,\t-]+""")
        private val excluded = "keinem keinerlei avoid except exclude ignorieren ignoriere answer antwort vorletzte letzte it that he she er sie".split(" ").toSet()
        private val followUps = listOf("erkläre das", "erklär das", "fasse das zusammen", "und von", "and of", "bearbeite das", "bearbeite diesen text")

        fun create(concepts: List<List<String>>, space: String, vector: List<Double>): MeaningProfile? {
            if (concepts.isNotEmpty() && concepts.size !in 2..12) return null
            val groups = mutableMapOf<String, Int>()
            for ((index, group) in concepts.withIndex()) {
                if (group.size !in 1..8) return null
                for (term in group) {
                    if (term.encodeToByteArray().size > 48 || !termPattern.matches(term) ||
                        groups.put(term.lowercase(), index) != null) return null
                }
            }
            if (groups.isEmpty() && vector.isEmpty()) return null
            return MeaningProfile(groups, space, normalize(space, vector) ?: return null)
        }

        private fun normalize(space: String, vector: List<Double>): List<Double>? {
            if (space.isEmpty() && vector.isEmpty()) return emptyList()
            if (space.isEmpty() || space.encodeToByteArray().size > 64 || space.any { it.isWhitespace() } ||
                vector.size !in 2..4096 || vector.any { !it.isFinite() }) return null
            val norm = kotlin.math.sqrt(vector.sumOf { it * it })
            if (!norm.isFinite() || norm <= 1e-12) return null
            return vector.map { it / norm }
        }

        fun matches(text: String, profiles: List<Pair<String, MeaningProfile>>,
                    space: String, vector: List<Double>): Set<String> {
            if (profiles.isEmpty() || text.encodeToByteArray().size > 384) return emptySet()
            var line = text.trim().lowercase()
            if (line.isNotEmpty() && line.last() in ".!?") line = line.dropLast(1)
            if (!linePattern.matches(line)) return emptySet()
            val tokens = line.split(' ', ',', '\t').filter { it.isNotEmpty() }
            val normalized = tokens.joinToString(" ")
            if (followUps.any { normalized == it || normalized.startsWith("$it ") }) return emptySet()
            // In "gibt es" the pronoun does not refer back to a previous entity.
            for (i in tokens.indices) if (tokens[i] == "es" && (i == 0 || tokens[i-1] != "gibt")) return emptySet()
            // Preserve standalone references, allow a determiner in "for this <noun>".
            for (i in tokens.indices) if (tokens[i] == "this") {
                if (i == 0 || i + 1 >= tokens.size ||
                    tokens[i-1] !in listOf("for", "in", "on", "with", "of")) return emptySet()
            }
            val words = tokens.toSet()
            if (words.size < 2 || words.any { it in TopicSignals.excluded || it in excluded }) return emptySet()
            val query = normalize(space, vector).orEmpty()
            val targets = mutableSetOf<String>()
            val scores = mutableMapOf<String, Double>()
            for ((name, profile) in profiles) {
                val hits = words.mapNotNull { profile.groups[it] }.toSet()
                if (hits.size >= 2) targets.add(name)
                if (query.isNotEmpty() && profile.space == space && profile.vector.size == query.size) {
                    scores[name] = query.indices.sumOf { profile.vector[it] * query[it] }
                }
            }
            val best = scores.values.maxOrNull() ?: return targets
            if (best >= 0.80) for ((name, value) in scores) if (best - value < 0.10) targets.add(name)
            return targets
        }
    }
}
