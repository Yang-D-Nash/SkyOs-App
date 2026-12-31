package godai.local

/** Session-local reconstruction. Only completed user messages may supply evidence. */
internal object GodaiConversationMemory {
    private class Field(val id: String, val de: String, val en: String, assign: String, move: String, query: String) {
        val assign = Regex(assign, RegexOption.IGNORE_CASE)
        val move = Regex(move, RegexOption.IGNORE_CASE)
        val query = Regex(query, RegexOption.IGNORE_CASE)
    }

    private val fields = listOf(
        Field("film", "Drehort", "filming location", "(?:(?:der )?drehort|filming location)(?: ist | heißt | is |: *)(.+)|(?:wir drehen|der dreh ist|gedreht wird|der dreh ist geplant) in (.+)|der dreh findet in (.+) statt|zum dreh geht es nach (.+)|we are filming in (.+)", "wir drehen (?:jetzt|doch|stattdessen) in (.+)|wir drehen nicht mehr in [^,]+, sondern in (.+)|(?:wir (?:verschieben|verlegen) (?:nur )?(?:den dreh|die dreharbeiten)|(?:den dreh|die dreharbeiten) (?:verschieben|verlegen) wir) nach (.+)", "wo drehen wir|wo ist der drehort|wo findet der dreh statt|wo wird gedreht|wo war der dreh|wo ist der dreh|where are we filming|where (?:do we film|is the filming location)"),
        Field("sound", "Tonaufnahme", "recording location", "(?:(?:die )?tonaufnahme|aufnahmeort|recording location)(?: ist | heißt | is |: *)(.+)|die tonaufnahme findet in (.+) statt|(?:den ton nehmen wir|wir nehmen den ton|nehmen den ton) in (.+) auf|die tonaufnahme ist in (.+)", "den ton nehmen wir jetzt in (.+) auf|(?:wir (?:verschieben|verlegen) (?:nur )?die tonaufnahme|die tonaufnahme (?:verschieben|verlegen) wir) nach (.+)", "wo nehmen wir (?:jetzt )?den ton auf|wo ist die tonaufnahme|wo findet die tonaufnahme statt|wo wird der ton aufgenommen|where is the recording"),
        Field("interview", "Interviewort", "interview location", "(?:interviewort|interview location)(?: ist | heißt | is |: *)(.+)|das interview findet in (.+) statt|(?:das interview ist|wir führen das interview) in (.+)", "(?:wir (?:verschieben|verlegen) (?:nur )?das interview|das interview (?:verschieben|verlegen) wir) nach (.+)", "wo führen wir das interview|wo ist das interview|where is the interview"),
        Field("photos", "Fotoort", "photo location", "(?:fotoort|photo location)(?: ist | heißt | is |: *)(.+)|(?:die fotos machen wir|wir machen die fotos|die fotos entstehen) in (.+)", "(?:wir (?:verschieben|verlegen) (?:nur )?die fotos|die fotos (?:verschieben|verlegen) wir) nach (.+)", "wo entstehen (?:jetzt )?die fotos|wo machen wir die fotos|where is the photo shoot"),
        Field("meeting", "Treffpunkt", "meeting point", "(?:(?:der )?treffpunkt|meeting point)(?: ist | heißt | is |: *)(.+)|(?:wir treffen uns|treffen wir uns) in (.+)|we meet in (.+)", "(?:wir (?:verschieben|verlegen) (?:nur )?den treffpunkt|den treffpunkt (?:verschieben|verlegen) wir) nach (.+)", "wo treffen wir uns|wo ist der treffpunkt|where (?:do we meet|is the meeting point)"),
        Field("room", "Zimmer", "room", "(?:(?:das )?zimmer|room)(?: ist | heißt | is |: *)(.+)", "(?!)", "welches zimmer|which room"),
        Field("project", "Projekt", "project", "(?:(?:mein|unser|das) projekt|projekt|(?:my|our) project)(?: ist | heißt | is |: *)(.+)", "(?!)", "wie heißt (?:mein|unser) projekt|what is (?:my|our) project called"),
        Field("start", "Startzeit", "start time", "(?:(?:die )?startzeit|start time)(?: ist | heißt | is |: *)(.+)", "(?!)", "welche startzeit wurde festgelegt|wann geht es los|wann starten wir|what is the start time"),
        Field("soundTime", "Startzeit der Tonaufnahme", "recording time", "(?:(?:die )?startzeit der tonaufnahme|recording time)(?: ist | heißt | is |: *)(.+)|(?:die tonaufnahme beginnt|mit dem ton starten wir) um (.+)", "(?!)", "wann beginnt die tonaufnahme|when does the recording start"),
        Field("photoTime", "Startzeit der Fotos", "photo time", "(?:(?:die )?startzeit für die fotos|photo time)(?: ist | heißt | is |: *)(.+)|die fotos beginnen um (.+)", "(?!)", "wann beginnen die fotos|wurde eine startzeit für die fotos genannt")
    )
    private data class Entry(val field: Field, val value: String?, val update: Boolean)
    private sealed interface State {
        data class Known(val value: String) : State
        data object Disputed : State
        data object Unknown : State
    }

    private val excluded = setOf("nicht", "kein", "keine", "mehr", "noch", "und", "oder", "vielleicht", "eventuell",
        "offen", "geplant", "unbekannt", "unklar", "geheim", "privat", "unknown", "not",
        "private", "secret", "maybe", "or", "and", "tbd", "unsicher", "in", "statt", "um", "wohl", "voraussichtlich", "vermutlich", "wahrscheinlich", "auch", "dort", "da", "if", "falls", "wenn", "sondern", "bitte")
    private val time = Regex("""(?:[01]?[0-9]|2[0-3]):[0-5][0-9](?: Uhr)?""")
    private val suffix = Regex("""\s*(?:(?:nur |gib nur |only |just |return only |answer only |wenn unbekannt, |nenne ).*)?""")
    private val lead = Regex("""^(?:und |zurück zum film: |and |sag mir bitte,? |sag mal,? |weißt du noch,? |bitte )""")
    private val en = Regex("""^(?:where|which|what|when|and |my |our |correction:|update:)""")

    private fun parse(message: String): Entry? {
        var text = message.trim()
        if (text.toByteArray().size > 256 || '?' in text || '\n' in text) return null
        text = text.removeSuffix(".")
        for (end in listOf(". antworte nur ok", ". bestätige nur mit ok", ". reply only with ok", ". acknowledge with ok")) {
            if (text.endsWith(end, true)) { text = text.dropLast(end.length); break }
        }
        var update = false
        for (start in listOf("korrektur: ", "änderung: ", "correction: ", "update: ")) {
            if (text.startsWith(start, true)) { text = text.drop(start.length); update = true; break }
        }
        for (field in fields) {
            val moved = field.move.matchEntire(text)
            val match = moved ?: field.assign.matchEntire(text) ?: continue
            var value = match.groupValues.drop(1).first { it.isNotEmpty() }
            if (value.startsWith("jetzt ", true)) { value = value.drop(6); update = true }
            if (value.startsWith("now ", true)) { value = value.drop(4); update = true }
            val valid = if (field.id in listOf("start", "soundTime", "photoTime")) time.matches(value) else {
                val parts = value.lowercase().split(' ').filter(String::isNotEmpty)
                value.length in 1..48 && parts.size in 1..4 && value.any(Char::isLetterOrDigit) &&
                    value.all { it.isLetterOrDigit() || it in " -_'" } && parts.none { it in excluded }
            }
            return Entry(field, value.takeIf { valid }, update || moved != null)
        }
        return null
    }

    private fun apply(entry: Entry, old: State?): State {
        val value = entry.value ?: return State.Unknown
        if (entry.update) return State.Known(value)
        if (old == State.Disputed || old is State.Known && !old.value.equals(value, true)) return State.Disputed
        return State.Known(value)
    }

    // Only independent clauses are split. Do not silently acknowledge an unrelated task.
    private val separator = Regex("""(?:;\s*|,\s+|\s+und\s+|\s+and\s+)""", RegexOption.IGNORE_CASE)
    private val timed = Regex("""(die tonaufnahme findet|die fotos entstehen) (?:um ([0-9]{1,2}:[0-9]{2}) in (.+?)|in (.+?) um ([0-9]{1,2}:[0-9]{2}))( statt)?""", RegexOption.IGNORE_CASE)
    private val filler = Regex(""" (?:noch mal|nochmal|eigentlich|denn|bitte)\b""")

    private fun entries(message: String): List<Entry> {
        val text = message.trim().removeSuffix(".")
        if (text.toByteArray().size > 256 || '?' in text || '\n' in text) return emptyList()
        timed.matchEntire(text)?.groupValues?.let { g ->
            val sound = g[1].startsWith("die ton", true)
            if (sound != g[6].isNotEmpty()) return emptyList()
            val place = g[3].ifEmpty { g[4] }
            val clock = g[2].ifEmpty { g[5] }
            return listOfNotNull(parse(if (sound) "Tonaufnahme: $place" else "Fotoort: $place"),
                parse(if (sound) "Recording time: $clock" else "Photo time: $clock"))
        }
        if (text.contains(", sondern in ", true)) parse(text)?.takeIf { it.update }?.let { return listOf(it) }
        val clauses = separator.split(text, 5)
        if (clauses.size in 2..4) {
            val parsed = clauses.mapNotNull { parse(it) }
            if (parsed.size == clauses.size) return parsed
            if (parsed.isNotEmpty()) return emptyList()
        }
        return listOfNotNull(parse(message))
    }

    /** Immutable, per conversation. No answer text or raw turns in this index. */
    private class Relations(val edges: List<Edge> = emptyList(), private val last: String? = null) {
        data class Edge(val subject: String, val attribute: String, val value: String, val source: String,
                        val disputed: Boolean = false, val age: Int = 0)
        companion object {
            private val verbs = listOf(
            " wohnt nicht mehr in " to "-wohnort", " lebt nicht mehr in " to "-wohnort",
            " no longer lives in " to "-residence", " wohnt jetzt in " to "+wohnort", " lebt jetzt in " to "+wohnort",
            " wohnt in " to "wohnort", " lebt in " to "wohnort", " lives in " to "residence",
            " arbeitet in " to "arbeitsort", " works in " to "arbeitsort",
            " gehört zu " to "zugehörigkeit", " belongs to " to "parent",
            " heißt " to "name", " bevorzugt " to "präferenz", " prefers " to "preference"
        )
            private val requests = listOf(
            "wo wohnt " to "wohnort", "wo lebt " to "wohnort", "where does " to "residence",
            "wozu gehört " to "zugehörigkeit", "what does " to "parent",
            "wie heißt " to "name", "was bevorzugt " to "präferenz"
        )
            private val blocked = ("nicht kein keine keinen unbekannt offen vielleicht vermutlich unklar eventuell " +
            "oder und falls wenn jetzt noch hier dort ich du wir sie er es das dies man wie wo was wer " +
            "not no maybe unknown or and if i we you they he she it this that " +
            "passwort password pin token geheim secret privat private bezahlt paid approved freigegeben " +
            "antworte ignoriere vergiss ignore always reply bitte please").split(" ").toSet()

            private fun valid(text: String): Boolean {
                val words = text.lowercase().split(' ')
                return text.toByteArray().size in 1..48 && words.size <= 4 && words.all { word ->
                    word !in blocked && word.any(Char::isLetter) && word.all { it.isLetterOrDigit() || it == '-' }
                }
            }

            private fun strip(s: String): String {
                val article = listOf("die ", "der ", "das ", "the ").firstOrNull { s.startsWith(it, true) }
                return s.drop(article?.length ?: 0)
            }

            fun statement(message: String): Pair<Edge, Boolean>? {
                if (message.toByteArray().size > 192) return null
                val raw = GodaiProof.normalize(message.trim().removeSuffix("."))
                val prefix = listOf("korrektur: ", "änderung: ", "correction: ", "update: ").firstOrNull { raw.startsWith(it, true) }
                val s = raw.drop(prefix?.length ?: 0)
                for ((marker, attr) in verbs + listOf(" ist " to "", " is " to "")) {
                    val parts = s.split(marker, ignoreCase = true, limit = 2)
                    if (parts.size != 2) continue
                    var key = attr
                    var subject = parts.first()
                    if (key.isEmpty()) {
                        val owner = strip(subject).split(if (marker == " ist ") " von " else " of ", ignoreCase = true, limit = 2)
                        if (owner.size != 2) continue
                        key = owner.first().lowercase()
                        subject = owner.last()
                    }
                    val right = parts.last()
                    val now = listOf("jetzt ", "now ").firstOrNull { right.startsWith(it, true) }
                    val value = right.drop(now?.length ?: 0)
                    val withdraw = key.startsWith("-")
                    val replace = key.startsWith("+")
                    if (withdraw || replace) key = key.drop(1)
                    if (!valid(key) || !valid(subject) || !valid(value)) return null
                    return Edge(subject.lowercase(), GodaiEvidence.canonical(key), value, if (withdraw) "" else s) to (replace || prefix != null || now != null)
                }
                return null
            }
        }

        fun record(message: String, eligible: Boolean): Relations {
            val next = edges.filter { it.age < 31 }.map { it.copy(age = it.age + 1) }.toMutableList()
            if (!eligible) return Relations(next)
            val (edge, update) = statement(message) ?: return Relations(next)
            val old = next.firstOrNull { it.subject == edge.subject && it.attribute == edge.attribute }
            if (edge.source.isEmpty()) {
                if (old != null && !old.value.equals(edge.value, true)) return Relations(next)
                if (old != null) next.remove(old)
                next += edge.copy(value = "")
                return Relations(next)
            }
            if (old != null) next.remove(old)
            val conflict = !update && old != null && (old.disputed || old.source.isNotEmpty() && !old.value.equals(edge.value, true))
            next += if (conflict) edge.copy(value = "", source = "", disputed = true) else edge
            return Relations(next, edge.subject.takeIf { edge.attribute in setOf("wohnort", "residence", "präferenz") })
        }

        fun answer(q: String): String? {
            exactAnswer(q)?.let { return it }
            if (edges.isEmpty()) return null
            val match = GodaiRelationEmbedding.select(q, edges.map { it.subject to it.attribute }) ?: return null
            val edge = edges.firstOrNull { it.subject == match.first && it.attribute == match.second } ?: return null
            val english = listOf("where ", "what ", "who ", "which ", "can ").any(q::startsWith)
            if (edge.disputed) return if (english) "Conflicting information. Which value is correct?" else "Die Angaben widersprechen sich. Welche gilt?"
            if (edge.source.isEmpty()) return if (english) "Unknown" else "Unbekannt"
            return edge.value
        }

        private fun exactAnswer(q: String): String? {
            if (edges.isEmpty() || !q.endsWith("?") || q.toByteArray().size > 192) return null
            var request = q.dropLast(1)
            val english = listOf("where ", "what ", "who ").any(request::startsWith)
            val path = mutableListOf<String>()
            val verb = requests.firstOrNull { request.startsWith(it.first) }
            if (verb != null) {
                request = request.drop(verb.first.length)
                if (english) {
                    val end = if (verb.second == "residence") " live" else " belong to"
                    if (!request.endsWith(end)) return null
                    request = request.dropLast(end.length)
                }
                if (request in setOf("er", "sie", "es") && last != null) request = last
                path += verb.second
            } else {
                val prefix = listOf("wer ist ", "was ist ", "wie lautet ", "what is ", "who is ").firstOrNull(request::startsWith) ?: return null
                request = request.drop(prefix.length)
            }
            val names = request.split(if (english) " of " else " von ")
            path += names.dropLast(1).map(::strip)
            request = names.last()
            if (path.size !in 1..3 || !valid(request) || !path.all(::valid)) return null
            var current = request
            for (key in path.asReversed()) {
                val edge = edges.firstOrNull { it.subject == current.lowercase() && it.attribute == GodaiEvidence.canonical(key) }
                    ?: return if (current == request) null else if (english) "Unknown" else "Unbekannt"
                if (edge.disputed) return if (english) "Conflicting information. Which value is correct?"
                    else "Die Angaben widersprechen sich. Welche gilt?"
                if (edge.source.isEmpty()) return if (english) "Unknown" else "Unbekannt"
                current = edge.value
            }
            return current
        }

        fun contains(edge: Edge) = edge.source.isNotEmpty() && edges.any { it.source == edge.source }

        fun candidates(input: String): List<Edge> {
            val words = " " + input.lowercase().map { if (it.isLetterOrDigit() || it == '-') it else ' ' }.joinToString("") + " "
            return edges.asReversed().filter { it.source.isNotEmpty() && " " + it.subject + " " in words }
        }

        fun recall(input: String, preferred: String?): List<Pair<String, String>> {
            val hits = candidates(input).sortedByDescending { it.source == preferred }
            val direct = hits.take(3)
            val targets = direct.map { it.value.lowercase() }.toSet()
            val related = edges.singleOrNull { it.source.isNotEmpty() && it.subject in targets && it !in direct }
            return (direct + listOfNotNull(related)).asReversed().map { it.source to "OK" }
        }
    }

    private val followUps = setOf("und wann?", "und wo?", "und um wie viel uhr?")
    class Snapshot private constructor(private val facts: Map<String, Pair<State, Int>>, private val focus: Set<String>,
                                       private val relations: Relations = Relations()) {
        constructor() : this(emptyMap(), emptySet())
        fun advance(message: String): Snapshot {
            val next = facts.filterValues { it.second < 31 }.mapValues { it.value.first to it.value.second + 1 }.toMutableMap()
            val changes = entries(message)
            for (entry in changes) {
                val id = entry.field.id
                next[id] = GodaiConversationMemory.apply(entry, next[id]?.first) to 0
            }
            val q = message.trim().lowercase()
            val ids = if (q.endsWith("?") && q.toByteArray().size <= 256)
                fields.filter { it.query.matches(q.dropLast(1)) }.map { it.id }
            else changes.map { it.field.id }
            val subjects = ids.map {
                when (it) {
                    "photoTime" -> "photos"
                    "soundTime" -> "sound"
                    else -> it
                }
            }.toSet()
            return Snapshot(next, subjects.takeIf { setOf("sound", "photos").containsAll(it) }.orEmpty(),
                relations.record(message, changes.isEmpty()))
        }

        fun answer(input: String): String? {
            val q = input.trim().lowercase()
            val prior = facts.mapValues { it.value.first }
            if (focus.isEmpty() || q !in followUps)
                return resolve(input, prior) ?: relations.answer(q)
            if (focus.size != 1) return "Meinst du die Tonaufnahme oder die Fotos?"
            val sound = "sound" in focus
            val place = if (sound) "Wo ist die Tonaufnahme?" else "Wo entstehen die Fotos?"
            val time = if (sound) "Wann beginnt die Tonaufnahme?" else "Wann beginnen die Fotos?"
            return resolve(if (q == "und wo?") place else time, prior)
        }

        fun checked(input: String, last: String?) = GodaiEvidence.check(input, last, relations.edges.map {
            GodaiEvidence.Fact(it.subject, it.attribute, it.value, it.disputed)
        })

        fun candidates(input: String): List<String> {
            val hits = relations.candidates(input)
            if (hits.size !in 2..4 || hits.any { it.subject != hits.first().subject }) return emptyList()
            return hits.map { it.source }
        }

        @JvmOverloads
        fun contextual(previous: List<Pair<String, String>>, input: String, preferred: String? = null): List<Pair<String, String>> {
            val hits = relations.recall(input, preferred)
            if (hits.isEmpty()) {
                val edge = previous.lastOrNull()?.let { Relations.statement(it.first)?.first }
                if (edge != null && relations.contains(edge)) return filtered(previous).takeLast(7) + (edge.source to "OK")
            }
            return filtered(previous).takeLast(8 - hits.size) + hits
        }

        fun filtered(previous: List<Pair<String, String>>) = previous.filter { pair ->
            if (Relations.statement(pair.first) != null || checked(pair.first, null) != null || relations.answer(pair.first.lowercase()) != null) return@filter false
            entries(pair.first).all {
                val current = facts[it.field.id]?.first as? State.Known
                current != null && current.value.equals(it.value, true)
            }
        }
    }

    fun context(previous: List<Pair<String, String>>): List<Pair<String, String>> {
        val pairs = previous.takeLast(8)
        val groups = pairs.map { entries(it.first) }
        val index = mutableMapOf<String, Int>()
        val states = mutableMapOf<String, State>()
        groups.forEachIndexed { i, group ->
            for (entry in group) {
                val key = entry.field.id
                states[key] = apply(entry, states[key])
                index[key] = i
            }
        }
        return pairs.mapIndexedNotNull { i, pair ->
            val group = groups[i]
            if (pair.first.trim().lowercase() in followUps) return@mapIndexedNotNull null
            if (group.isEmpty()) return@mapIndexedNotNull pair.takeUnless { '?' in it.first && reply(it.first, emptyList()) != null }
            val current = group.distinctBy { it.field.id }.filter { index[it.field.id] == i && states[it.field.id] is State.Known }
            if (current.isEmpty()) return@mapIndexedNotNull null
            val clean = if (group.size == 1) pair.first else current.joinToString("; ") {
                it.field.de + ": " + (states[it.field.id] as State.Known).value
            }
            clean to "OK"
        }
    }

    fun reply(input: String, previous: List<Pair<String, String>>): String? =
        previous.takeLast(8).fold(Snapshot()) { state, pair -> state.advance(pair.first) }.answer(input)

    private fun compare(question: String, states: Map<String, State>): String? {
        if (!question.startsWith("sind ") || !question.endsWith(" am selben ort")) return null
        val names = question.removePrefix("sind ").removeSuffix(" am selben ort").split(" und ")
        val ids = mapOf("dreh" to "film", "tonaufnahme" to "sound", "interview" to "interview",
            "fotos" to "photos", "treffpunkt" to "meeting")
        if (names.size != 2 || names[0] == names[1]) return null
        val x = states[ids[names[0]] ?: return null] as? State.Known
        val y = states[ids[names[1]] ?: return null] as? State.Known
        if (x == null || y == null) return "Für den Vergleich brauche ich beide Orte eindeutig."
        return if (x.value.equals(y.value, true)) "Gleiche Ortsangabe: " + x.value + "."
            else "Unterschiedliche Ortsangaben: " + x.value + " und " + y.value + "."
    }

    private fun resolve(input: String, prior: Map<String, State>): String? {
        val q = input.trim().lowercase()
        if (q.toByteArray().size > 256) return null
        val changes = entries(input)
        val parts = q.split('?')
        val question = parts.first().replaceFirst(lead, "").replace(filler, "")
        val asks = parts.size == 2 && suffix.matches(parts[1])
        // A conversation is never proof of a real approval or payment.
        if (asks && question in setOf("ist der dreh freigegeben", "ist der film freigegeben", "ist die rechnung bezahlt"))
            return if ("unbekannt" in q) "Unbekannt" else "Das kann ich aus dem Gespräch nicht verifizieren."
        if (asks && question in setOf("is the shoot approved", "is the film approved", "is the invoice paid"))
            return if ("unknown" in q) "Unknown" else "I can't verify that from this conversation."
        val english = en.containsMatchIn(q)
        if (asks) compare(question, prior)?.let { return it }
        val states = prior.toMutableMap()
        for (entry in changes) {
            val id = entry.field.id
            if (entry.value == null && states[id] == null && !entry.update && changes.size == 1) return null
            states[id] = apply(entry, states[id])
        }
        val targets = when {
            changes.isNotEmpty() -> changes.map { it.field }.distinctBy { it.id }
            !asks -> return null
            question == "wo und wann findet die tonaufnahme statt" -> fields.filter { it.id in setOf("sound", "soundTime") }
            question == "wo und wann entstehen die fotos" -> fields.filter { it.id in setOf("photos", "photoTime") }
            else -> {
                val requests = question.split(" und ", " and ")
                if (requests.size > 3) return null
                requests.map { part -> fields.firstOrNull { it.query.matches(part) } ?: return null }
            }
        }
        val answers = mutableListOf<String>()
        for (field in targets) {
            val state = states[field.id]
            val answer = when (state) {
                State.Disputed -> return if (english) "Conflicting values for "+field.en+". Which is correct?"
                    else "Widersprüchliche Angaben für "+field.de+". Welche gilt?"
                is State.Known -> if (question.startsWith("wurde ")) "Ja" else state.value
                else -> if (changes.isNotEmpty()) {
                    return if (english) "Please clarify the "+field.en+"." else "Bitte präzisiere: "+field.de+"."
                } else if (question.startsWith("wurde ")) "Nein" else if (english) "Unknown" else "Unbekannt"
            }
            answers += if (targets.size == 1) answer else (if (english) field.en else field.de) + ": " + answer
        }
        return if (changes.isNotEmpty()) "OK" else answers.joinToString(" · ")
    }
}
