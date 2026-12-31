package de.skydown.godai.sdk.routing

import de.skydown.godai.sdk.Godai
import de.skydown.godai.sdk.routing.GodaiRouter.Decision

/** One instance per private conversation. No persistence or background work. */
class GodaiContext @JvmOverloads constructor(
    private val compression: Boolean = false,
    private val semanticMemory: Boolean = false,
    graph: Boolean = false
) {
    // One film per session. Edges address positions in the confirmed character list.
    private val relationships = semanticMemory && graph
    private val roles = mutableMapOf<Int, String>()
    private val roleBytes: Int get() = roles.values.sumOf { it.encodeToByteArray().size }

    private fun cast(): List<String> {
        val list = fields[Field.CHARACTERS] ?: return emptyList()
        val names = list.split(Regex("(?i) (und|and) |,")).map { it.trim() }
        val name = Regex("""[\p{L}0-9][\p{L}\p{M}0-9 ’'-]*""")
        if (names.size > 8 || names.map { it.lowercase() }.distinct().size != names.size ||
            !names.all { name.matches(it) }) return emptyList()
        return names
    }

    /** One confirmed story role per character. Remove the old role before replacing it. */
    @Synchronized fun rememberRole(character: String, role: String): Boolean {
        if (!relationships || closed || fields[Field.TITLE] == null || !validField(character) || !validField(role))
            return false
        val index = cast().indexOfFirst { it.lowercase() == character.lowercase() }
        if (index < 0) return false
        val label = role.trim()
        roles[index]?.let { return it == label }
        if (roleBytes + label.encodeToByteArray().size > 96) return false
        roles[index] = label
        dropTurns()
        return true
    }

    @Synchronized fun forgetRole(character: String): Boolean {
        if (!validField(character)) return false
        val index = cast().indexOfFirst { it.lowercase() == character.lowercase() }
        if (roles.remove(index) == null) return false
        dropTurns()
        return true
    }

    private fun relationship(query: String, original: String, decision: Decision): Turn? {
        val q = query.trim { it in ".?!" }
        val patterns = listOf(
            Triple("welche rolle hat ", "", "character/role"), Triple("what role does ", " have", "character/role"),
            Triple("welche figur hat die rolle ", "", "role/character"), Triple("who has the role ", "", "role/character"),
            Triple("in welchem film kommt ", " vor", "character/film"), Triple("which film features ", "", "character/film"),
            Triple("welches genre hat der film mit ", "", "character/film/genre"),
            Triple("what genre is the film featuring ", "", "character/film/genre"),
            Triple("welches genre hat der film mit der rolle ", "", "role/character/film/genre"),
            Triple("what genre is the film with the role ", "", "role/character/film/genre")
        )
        val (prefix, suffix, path) = patterns.lastOrNull { q.startsWith(it.first) } ?: return null
        val missing = Turn(Decision.Abstain(Godai.Status.NO_MATCH, Godai.Evidence.INSUFFICIENT))
        val title = fields[Field.TITLE] ?: return missing
        if (!q.endsWith(suffix)) return missing
        val key = q.removePrefix(prefix).removeSuffix(suffix)
        val names = cast()
        val result = if (path.startsWith("role/")) {
            val matches = roles.filterValues { it.lowercase() == key }
            if (matches.size > 1) return Turn(Decision.Abstain(Godai.Status.CONFLICT, Godai.Evidence.NONE))
            val index = matches.keys.firstOrNull() ?: return missing
            if (index !in names.indices) return missing
            if (path == "role/character") names[index] else fields[Field.GENRE]
        } else {
            val index = names.indexOfFirst { it.lowercase() == key }
            if (index < 0) return missing
            when (path) {
                "character/role" -> roles[index]
                "character/film" -> title
                else -> fields[Field.GENRE]
            }
        } ?: return missing
        if (original.encodeToByteArray().size + result.encodeToByteArray().size > 768)
            return Turn(Decision.Abstain(Godai.Status.INPUT_LIMIT, Godai.Evidence.NONE))
        return Turn(decision, Reference(result, "session/graph/" + path, ""))
    }

    enum class Field(val key: String) { TITLE("title"), GENRE("genre"), CHARACTERS("characters") }
    private val fields = mutableMapOf<Field, String>()
    private val fieldBytes: Int get() = roleBytes + fields.values.sumOf { it.encodeToByteArray().size }

    private fun topic(query: String): Field? = when (query) {
        "wie heißt unser film", "wie heisst unser film", "wie lautet der filmtitel",
        "wie heißt der film", "was ist der filmtitel", "what is the film title",
        "what is our film called", "what is the title of our film" -> Field.TITLE
        "welches genre hat unser film", "welches genre hat der film", "was ist das genre",
        "what genre is our film", "what is the genre" -> Field.GENRE
        "wer sind die hauptfiguren", "wer ist die hauptfigur", "wer sind unsere hauptfiguren",
        "who are the main characters", "who is the main character" -> Field.CHARACTERS
        else -> null
    }

    class Proposal internal constructor(val field: Field, val value: String)

    /** Proposal only. Nothing is retained until remember is called separately. */
    @Synchronized fun suggest(statement: String): Proposal? {
        if (!semanticMemory || closed || statement.length > 256 || statement.encodeToByteArray().size > 256) return null
        val forms = listOf(
            Field.TITLE to listOf("filmtitel: ", "unser film heißt ", "unser film heisst ", "der film heißt ", "film title: ", "our film is called ", "the film is called "),
            Field.GENRE to listOf("genre: ", "das genre ist ", "the genre is "),
            Field.CHARACTERS to listOf("hauptfiguren: ", "die hauptfigur ist ", "die hauptfiguren sind ", "main characters: ", "the main character is ", "the main characters are ")
        )
        val lower = statement.lowercase()
        for ((field, starts) in forms) {
            val prefix = starts.firstOrNull { lower.startsWith(it) } ?: continue
            val value = statement.drop(prefix.length).trim(' ').removeSuffix(".")
            if (!validField(value) || value.any { it in "?!;:." } ||
                value.lowercase().split(spaces).any { it in listOf("nicht", "kein", "keine", "not", "oder", "or") })
                return null
            return Proposal(field, value)
        }
        return null
    }

    private fun validField(value: String): Boolean {
        if (value.length > 96 ||
            value.any { it.isISOControl() || it == '\u2028' || it == '\u2029' || it.category == CharCategory.FORMAT }) return false
        val bytes = try { value.encodeToByteArray(throwOnInvalidSequence = true).size }
                    catch (_: java.nio.charset.CharacterCodingException) { return false }
        val text = value.trim()
        return bytes <= 96 && text.isNotEmpty() && !text.startsWith("#")
    }

    /** Host-confirmed private input only. Never call this on generated text. */
    @Synchronized fun remember(field: Field, value: String): Boolean {
        if (!semanticMemory || closed || !validField(value)) return false
        val text = value.trim()
        val old = fields[field]
        if (old == text) return true
        if (old != null) {
            if (relationships && field == Field.TITLE) fields.clear()
            if (field == Field.TITLE || field == Field.CHARACTERS) roles.clear()
            dropTurns()
        }
        var raw = unpack() ?: run { clear(); return false }
        fields[field] = text
        pending = null
        linked = false
        while (payload.size + fieldBytes > 384) {
            raw = raw.copyOfRange(history.removeAt(0).bytes, raw.size)
            payload = if (compression) pack(raw) else raw
        }
        return true
    }

    @Synchronized fun forget(field: Field): Boolean {
        if (fields.remove(field) == null) return false
        if (relationships && field == Field.TITLE) fields.clear()
        if (field == Field.TITLE || field == Field.CHARACTERS) roles.clear()
        // Old free-form replies may quote this value.
        dropTurns()
        return true
    }


    class Reference internal constructor(val text: String, val source: String, val revision: String)
    class Turn internal constructor(val decision: Decision, val reference: Reference? = null,
                                    internal val capital: Boolean = false)
    // The byte budget applies to the payload, not metadata or temporary buffers.
    private class Entry(val source: String, val revision: String, val capital: Boolean, val bytes: Int)
    private var payload = ByteArray(0)
    class Usage internal constructor(val turns: Int, val originalBytes: Int, val storedBytes: Int,
                                     val fieldCount: Int, val priorityBytes: Int)
    val usage: Usage @Synchronized get() = Usage(history.size, fieldBytes + history.sumOf { it.bytes },
        fieldBytes + payload.size, fields.size, fieldBytes)

    // NUL is excluded on input. A zero marker carries a two-byte distance and one-byte length.
    private fun pack(raw: ByteArray): ByteArray {
        val latest = IntArray(512) { -1 }
        val packed = ByteArray(raw.size)
        var i = 0
        var size = 0
        while (i < raw.size) {
            if (i + 5 <= raw.size) {
                val key = ((raw[i].toInt() and 255) * 31 + (raw[i+1].toInt() and 255) * 17 +
                    (raw[i+2].toInt() and 255)) and 511
                val prior = latest[key]
                latest[key] = i
                if (prior >= 0) {
                    var n = 0
                    while (n < 255 && i+n < raw.size && raw[prior+n] == raw[i+n]) n++
                    if (n >= 5) {
                        val distance = i - prior
                        packed[size++] = 0
                        packed[size++] = (distance shr 8).toByte()
                        packed[size++] = distance.toByte()
                        packed[size++] = n.toByte()
                        i += n
                        continue
                    }
                }
            }
            packed[size++] = raw[i++]
        }
        return packed.copyOf(size)
    }

    private fun unpack(): ByteArray? {
        if (!compression) return payload
        val raw = ByteArray(history.sumOf { it.bytes })
        var size = 0
        var i = 0
        while (i < payload.size) {
            if (payload[i].toInt() != 0) {
                if (size >= raw.size) return null
                raw[size++] = payload[i++]
            } else {
                if (i + 3 >= payload.size) return null
                val distance = (payload[i+1].toInt() and 255) * 256 + (payload[i+2].toInt() and 255)
                val n = payload[i+3].toInt() and 255
                if (distance !in 1..size || n < 5 || size+n > raw.size) return null
                repeat(n) {
                    raw[size] = raw[size-distance]
                    size++
                }
                i += 4
            }
        }
        return raw.takeIf { size == it.size }
    }

    private val history = mutableListOf<Entry>()
    private var pending: Turn? = null
    private var linked = false
    private var closed = false
    private val spaces = Regex("""[\s\p{Z}\u0085]+""")

    val count: Int @Synchronized get() = history.size

    @Synchronized fun clear() {
        roles.clear()
        fields.clear()
        dropTurns()
    }

    private fun dropTurns() {
        history.clear()
        payload = ByteArray(0)
        pending = null
        linked = false
    }

    @Synchronized fun close() {
        closed = true
        clear()
    }

    /** A newer request invalidates any unfinished turn. */
    @Synchronized fun begin(original: String): Turn {
        if (closed) return Turn(Decision.Abstain(Godai.Status.CLOSED, Godai.Evidence.NONE))
        val canLink = linked
        linked = false
        pending = null
        val decision = GodaiRouter.route(original)
        fun start(turn: Turn): Turn {
            when (turn.decision) {
                is Decision.Fact, is Decision.Rule, is Decision.Standard -> pending = turn
                else -> Unit
            }
            return turn
        }
        if (decision !is Decision.Standard && decision !is Decision.Fact) return start(Turn(decision))
        val q = original.replace(spaces, " ").trim().lowercase()
        if (decision is Decision.Fact)
            return start(Turn(decision, capital = "hauptstadt" in q || "capital of " in q))
        val missing = Turn(Decision.Abstain(Godai.Status.NO_MATCH, Godai.Evidence.INSUFFICIENT))
        if (relationships) relationship(q, original, decision)?.let { return start(it) }
        if (semanticMemory) topic(q.trim { it in ".?!" })?.let { field ->
            val text = fields[field] ?: return missing
            if (original.encodeToByteArray().size + text.encodeToByteArray().size > 768)
                return Turn(Decision.Abstain(Godai.Status.INPUT_LIMIT, Godai.Evidence.NONE))
            return start(Turn(decision, Reference(text, "session/user/" + field.key, "")))
        }
        if (q.startsWith("und von ") || q.startsWith("and of ")) {
            if (!canLink || history.lastOrNull()?.capital != true) return missing
            val question = (if (q.startsWith("und von ")) "Hauptstadt " else "Capital ") + q.drop(4)
            return when (val lookup = GodaiRouter.route(question)) {
                is Decision.Fact -> start(Turn(lookup, capital = true))
                is Decision.Abstain -> Turn(lookup)
                else -> missing
            }
        }
        val key = q.trim { it in ".?!" }
        val offset = when (key) {
            "erkläre das", "erklär das", "erkläre das genauer", "fasse das zusammen",
            "übersetze das ins englische", "übersetze das ins deutsche", "explain that",
            "explain it", "summarize that", "translate that into english", "translate that into german" -> 1
            "erkläre die vorletzte antwort", "explain the second last answer" -> 2
            else -> {
                val forms = listOf("erkläre die antwort von vor " to " runden", "explain the answer " to " turns ago")
                val (prefix, suffix) = forms.firstOrNull { key.startsWith(it.first) && key.endsWith(it.second) }
                    ?: return start(Turn(decision))
                val digit = key.removePrefix(prefix).removeSuffix(suffix)
                if (digit.length != 1 || digit[0] !in '1'..'8') return missing
                digit.toInt()
            }
        }
        if (!canLink || offset > history.size) return missing
        val entry = history[history.size - offset]
        if (original.encodeToByteArray().size + entry.bytes > 768)
            return Turn(Decision.Abstain(Godai.Status.INPUT_LIMIT, Godai.Evidence.NONE))
        val raw = unpack() ?: run { clear(); return missing }
        val startByte = history.take(history.size - offset).sumOf { it.bytes }
        val text = try { raw.decodeToString(startByte, startByte + entry.bytes, throwOnInvalidSequence = true) }
                   catch (_: java.nio.charset.CharacterCodingException) { clear(); return missing }
        return start(Turn(decision, Reference(text, entry.source, entry.revision)))
    }

    /** Call once after successful local completion. Only standard accepts host text. */
    @Synchronized fun finish(turn: Turn, answer: String? = null): Boolean {
        if (closed || pending !== turn) return false
        pending = null
        val ref = when (val d = turn.decision) {
            is Decision.Fact -> if (answer == null) Reference(d.answer.text, d.answer.source, d.answer.revision) else return false
            is Decision.Rule -> if (answer == null) Reference(d.answer.text, d.answer.source, d.answer.revision) else return false
            is Decision.Standard -> Reference(answer ?: return false, "", "")
            else -> return false
        }
        if (ref.text.length > 384 || '\u0000' in ref.text || ref.text.all { it.isWhitespace() || it == '\u0085' }) return false
        val bytes = try { ref.text.encodeToByteArray(throwOnInvalidSequence = true) }
                    catch (_: java.nio.charset.CharacterCodingException) { return false }
        if (bytes.size > 384) return false
        var raw = (unpack() ?: run { clear(); return false }) + bytes
        val capacity = 384 - fieldBytes
        val saved = history.toList()
        history.add(Entry(ref.source, ref.revision, turn.capital, bytes.size))
        // Rebuild after eviction so references can never retain removed answers.
        while (true) {
            if (history.size <= 8) {
                val next = if (compression) pack(raw) else raw
                if (next.size <= capacity) {
                    payload = next
                    break
                }
            }
            if (history.size == 1) {
                history.clear()
                history.addAll(saved)
                return false
            }
            raw = raw.copyOfRange(history.removeAt(0).bytes, raw.size)
        }
        linked = true
        return true
    }

    @Synchronized fun cancel(turn: Turn) {
        if (pending === turn) pending = null
    }
}
