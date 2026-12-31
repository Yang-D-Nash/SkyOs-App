package de.skydown.godai.sdk.routing

import de.skydown.godai.sdk.routing.GodaiEntityGraph.Kind
import de.skydown.godai.sdk.routing.GodaiEntityGraph.Entity
import de.skydown.godai.sdk.routing.GodaiEntityGraph.Result as GraphResult

/** Private focus over a session-owned graph. Only confirmed entities enter focus. */
class GodaiCoreference {
    class Choice internal constructor(internal val form: Form, options: List<String>) {
        val names: List<String> = java.util.Collections.unmodifiableList(options.toList())
        val question = if (form.de) "Wen oder was meinst du?" else "Who or what do you mean?"
    }
    sealed class Result {
        class Graph(val result: GraphResult) : Result()
        class Ask(val choice: Choice) : Result()
        object Stale : Result()
    }
    internal class Form(val kind: Kind, val prefix: String, val suffix: String,
                        val aliases: List<String>, val de: Boolean) {
        fun query(name: String) = prefix + name + suffix
    }
    private companion object {
        val forms = listOf(
            Form(Kind.PERSON, "wo arbeitet ", "", listOf("sie", "er", "diese person"), true),
            Form(Kind.PERSON, "where does ", " work", listOf("she", "he", "this person"), false),
            Form(Kind.PERSON, "was besitzt ", "", listOf("sie", "er", "diese person"), true),
            Form(Kind.PERSON, "what does ", " own", listOf("she", "he", "this person"), false),
            Form(Kind.PERSON, "welches ereignis besucht ", "", listOf("sie", "er", "diese person"), true),
            Form(Kind.PERSON, "which event does ", " attend", listOf("she", "he", "this person"), false),
            Form(Kind.ORGANIZATION, "wo hat ", " ihren sitz", listOf("sie", "diese firma", "diese organisation"), true),
            Form(Kind.ORGANIZATION, "where is ", " based", listOf("it", "this company", "this organization"), false),
            Form(Kind.ORGANIZATION, "wer arbeitet bei ", "", listOf("ihr", "dieser firma", "dieser organisation"), true),
            Form(Kind.ORGANIZATION, "who works at ", "", listOf("it", "this company", "this organization"), false),
            Form(Kind.EVENT, "wo findet ", " statt", listOf("es", "dieses ereignis"), true),
            Form(Kind.EVENT, "where does ", " take place", listOf("it", "this event"), false),
            Form(Kind.EVENT, "wer besucht ", "", listOf("es", "dieses ereignis"), true),
            Form(Kind.EVENT, "who attends ", "", listOf("it", "this event"), false),
            Form(Kind.OBJECT, "wem gehört ", "", listOf("es", "dieser gegenstand"), true),
            Form(Kind.OBJECT, "who owns ", "", listOf("it", "this object"), false)
        )
    }
    private val graph = GodaiEntityGraph()
    private val focus = mutableListOf<Entity>()
    private val known = mutableMapOf<String, Entity>()
    private var pending: Choice? = null
    private var proposal: GodaiEntityGraph.Proposal? = null
    private var closed = false

    private fun resetFocus() {
        pending = null
        proposal = null
        focus.clear()
    }

    @Synchronized fun suggest(statement: String): GodaiEntityGraph.Proposal? {
        resetFocus()
        return graph.suggest(statement).also { proposal = it }
    }

    @Synchronized fun confirm(item: GodaiEntityGraph.Proposal): Boolean {
        if (item !== proposal || !graph.confirm(item)) return false
        resetFocus()
        focus.addAll(listOfNotNull(item.subject, item.target))
        for (entity in focus) known[entity.name.lowercase()] = entity
        return true
    }

    /** Explicit topic selection, for example two confirmed people in the same scene. */
    @Synchronized fun select(names: List<String>): Boolean {
        resetFocus()
        if (closed || names.size !in 1..16 || names.any { it.encodeToByteArray().size > 64 }) return false
        val keys = names.map { it.lowercase() }
        val items = keys.mapNotNull { known[it] }
        if (items.size != keys.size || keys.toSet().size != keys.size) return false
        focus.addAll(items)
        return true
    }

    @Synchronized fun route(text: String): Result {
        if (closed) return Result.Graph(GraphResult.Closed)
        pending = null
        proposal = null
        val decision = GodaiRouter.route(text)
        if (decision !is GodaiRouter.Decision.Standard) {
            resetFocus()
            return Result.Graph(GraphResult.Routed(decision))
        }
        val key = text.trim().replace(Regex("""[\s\p{Z}\u0085]+"""), " ").lowercase().trim { it in ".?!" }
        for (form in forms) {
            if (form.aliases.any { form.query(it) == key }) {
                val names = focus.filter { it.kind == form.kind }.map { it.name }
                if (names.isEmpty()) { resetFocus(); return Result.Graph(GraphResult.Missing) }
                if (names.size == 1) return resolve(form, names.first())
                val choice = Choice(form, names)
                pending = choice
                return Result.Ask(choice)
            }
        }
        resetFocus()
        val result = graph.route(text)
        if (result is GraphResult.Answer) {
            for (form in forms) {
                val subject = known.values.firstOrNull {
                    it.kind == form.kind && form.query(it.name.lowercase()) == key
                }
                if (subject != null) { focus.add(subject); break }
            }
            include(result.text)
        }
        return Result.Graph(result)
    }

    @Synchronized fun choose(choice: Choice, name: String): Result {
        if (closed) return Result.Graph(GraphResult.Closed)
        if (pending !== choice) return Result.Stale
        pending = null
        val match = if (name.encodeToByteArray().size <= 64)
            choice.names.firstOrNull { it.lowercase() == name.lowercase() } else null
        if (match == null) { resetFocus(); return Result.Graph(GraphResult.Missing) }
        return resolve(choice.form, match)
    }

    private fun resolve(form: Form, name: String): Result {
        val result = graph.route(form.query(name) + "?")
        resetFocus()
        if (result is GraphResult.Answer) { include(name); include(result.text) }
        return Result.Graph(result)
    }

    private fun include(name: String) {
        known[name.lowercase()]?.let { focus.add(it) }
    }

    @Synchronized fun forget(name: String): Boolean {
        resetFocus()
        if (!graph.forget(name)) return false
        known.remove(name.lowercase())
        return true
    }
    @Synchronized fun clear() { resetFocus(); known.clear(); graph.clear() }
    @Synchronized fun close() { closed = true; resetFocus(); known.clear(); graph.close() }
}
