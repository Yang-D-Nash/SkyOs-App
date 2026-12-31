package de.skydown.godai.sdk.routing

import java.time.LocalDate

/** Separate, bounded private router session. Only explicit confirmation changes the graph. */
class GodaiEntityGraph {
    enum class Kind { PERSON, PLACE, ORGANIZATION, OBJECT, EVENT }
    class Entity internal constructor(val kind: Kind, val name: String)
    class Proposal internal constructor(val subject: Entity, val relation: String? = null, val target: Entity? = null)
    sealed class Result {
        class Routed(val decision: GodaiRouter.Decision) : Result()
        class Answer(val text: String, val path: String) : Result()
        object Missing : Result()
        object Ambiguous : Result()
        object Closed : Result()
    }
    private data class Edge(val from: String, val relation: String, val to: String)
    private class Pattern(val marker: String, val suffix: String, val relation: String, val left: Kind, val right: Kind)
    private var nodes = mutableMapOf<String, Entity>()
    private val edges = mutableSetOf<Edge>()
    private var pending: Proposal? = null
    private var closed = false
    private val spaces = Regex("""[\s\p{Z}\u0085]+""")
    private val nameForm = Regex("""[\p{L}0-9][\p{L}\p{M}0-9 ’'-]*""")
    private val excluded = setOf("not","nicht","never","nie","oder","or","und","and","kein","keine")

    private val labels = listOf(
        Pair("person: ", Kind.PERSON),
        Pair("ort: ", Kind.PLACE),
        Pair("place: ", Kind.PLACE),
        Pair("organisation: ", Kind.ORGANIZATION),
        Pair("organization: ", Kind.ORGANIZATION),
        Pair("gegenstand: ", Kind.OBJECT),
        Pair("object: ", Kind.OBJECT),
        Pair("ereignis: ", Kind.EVENT),
        Pair("event: ", Kind.EVENT)
    )
    private val patterns = listOf(
        Pattern(" arbeitet bei ", "", "employer", Kind.PERSON, Kind.ORGANIZATION),
        Pattern(" works at ", "", "employer", Kind.PERSON, Kind.ORGANIZATION),
        Pattern(" works for ", "", "employer", Kind.PERSON, Kind.ORGANIZATION),
        Pattern(" hat seinen sitz in ", "", "base", Kind.ORGANIZATION, Kind.PLACE),
        Pattern(" hat ihren sitz in ", "", "base", Kind.ORGANIZATION, Kind.PLACE),
        Pattern(" is based in ", "", "base", Kind.ORGANIZATION, Kind.PLACE),
        Pattern(" besitzt ", "", "owns", Kind.PERSON, Kind.OBJECT),
        Pattern(" owns ", "", "owns", Kind.PERSON, Kind.OBJECT),
        Pattern(" besucht ", "", "attends", Kind.PERSON, Kind.EVENT),
        Pattern(" attends ", "", "attends", Kind.PERSON, Kind.EVENT),
        Pattern(" findet in ", " statt", "venue", Kind.EVENT, Kind.PLACE),
        Pattern(" takes place in ", "", "venue", Kind.EVENT, Kind.PLACE)
    )
    private val questions = listOf(
        Triple("wo arbeitet ", "", "employer"),
        Triple("where does ", " work", "employer"),
        Triple("wo hat ", " seinen sitz", "base"),
        Triple("wo hat ", " ihren sitz", "base"),
        Triple("where is ", " based", "base"),
        Triple("was besitzt ", "", "owns"),
        Triple("what does ", " own", "owns"),
        Triple("welches ereignis besucht ", "", "attends"),
        Triple("which event does ", " attend", "attends"),
        Triple("wo findet ", " statt", "venue"),
        Triple("where does ", " take place", "venue"),
        Triple("wo hat der arbeitgeber von ", " seinen sitz", "employer/base"),
        Triple("where is the employer of ", " based", "employer/base"),
        Triple("wo findet das ereignis statt, das ", " besucht", "attends/venue"),
        Triple("where is the event attended by ", " held", "attends/venue"),
        Triple("wem gehört ", "", "owner"),
        Triple("who owns ", "", "owner"),
        Triple("wer arbeitet bei ", "", "employee"),
        Triple("who works at ", "", "employee"),
        Triple("wer besucht ", "", "participant"),
        Triple("who attends ", "", "participant")
    )

    private fun entity(name: String, kind: Kind): Entity? {
        if (name.encodeToByteArray().size > 64 || !nameForm.matches(name) ||
            name.lowercase().split(' ').any { it in excluded }) return null
        return Entity(kind, name)
    }

    private fun parse(raw: String): Proposal? {
        if (raw.length > 256 || raw.encodeToByteArray().size > 256 ||
            raw.any { it.isISOControl() || it == '\u2028' || it == '\u2029' || it.category == CharCategory.FORMAT })
            return null
        val text = raw.replace(spaces, " ").trim().removeSuffix(".")
        val lower = text.lowercase()
        for ((prefix, kind) in labels) if (lower.startsWith(prefix)) {
            return Proposal(entity(text.drop(prefix.length), kind) ?: return null)
        }
        var found: Proposal? = null
        for (p in patterns) {
            val pos = text.indexOf(p.marker, ignoreCase = true)
            if (pos < 0) continue
            val tail = text.drop(pos + p.marker.length)
            if (found != null || !tail.lowercase().endsWith(p.suffix) || tail.lowercase().contains(p.marker)) return null
            val subject = entity(text.take(pos), p.left) ?: return null
            val target = entity(tail.dropLast(p.suffix.length), p.right) ?: return null
            if (subject.name.lowercase() == target.name.lowercase()) return null
            found = Proposal(subject, p.relation, target)
        }
        return found
    }

    @Synchronized fun suggest(statement: String): Proposal? {
        pending = if (closed) null else parse(statement)
        return pending
    }

    @Synchronized fun confirm(proposal: Proposal): Boolean {
        if (closed || pending !== proposal) return false
        pending = null
        val next = nodes.toMutableMap()
        for (item in listOfNotNull(proposal.subject, proposal.target)) {
            val key = item.name.lowercase()
            val old = next[key]
            if (old == null) next[key] = item else if (old.kind != item.kind) return false
        }
        if (next.size > 16 || next.values.sumOf { it.name.encodeToByteArray().size } > 384) return false
        if (proposal.relation != null && proposal.target != null) {
            val edge = Edge(proposal.subject.name.lowercase(), proposal.relation, proposal.target.name.lowercase())
            if (edges.size + lags.size >= 24 && edge !in edges) return false
            edges.add(edge)
        }
        nodes = next
        return true
    }

    /** Remove one confirmed relationship, keeping both entities and their other links. */
    @Synchronized fun unlink(statement: String): Boolean {
        pending = null
        if (closed) return false
        val p = parse(statement) ?: return false
        val relation = p.relation ?: return false
        val target = p.target ?: return false
        return edges.remove(Edge(p.subject.name.lowercase(), relation, target.name.lowercase()))
    }

    @Synchronized fun forget(name: String): Boolean {
        pending = null
        if (name.length > 64 || name.encodeToByteArray().size > 64) return false
        val key = name.lowercase()
        if (nodes.remove(key) == null) return false
        lags.keys.removeAll { it.from == key || it.to == key }
        dates.remove(key)
        edges.removeAll { it.from == key || it.to == key }
        return true
    }

    @Synchronized fun clear() { pending = null; nodes.clear(); edges.clear(); dates.clear(); lags.clear() }
    @Synchronized fun close() { closed = true; clear() }

    private val dates = mutableMapOf<String, LocalDate>()
    private val iso = Regex("""[0-9]{4}-[0-9]{2}-[0-9]{2}""")
    private fun day(text: String): LocalDate? {
        if (text.length != 10 || !iso.matches(text)) return null
        return try { LocalDate.parse(text).takeIf { it.year >= 1600 } }
        catch (_: java.time.format.DateTimeParseException) { null }
    }

    private fun relative(word: String, base: LocalDate): LocalDate? {
        val n = when (word) {
            "gestern", "yesterday" -> -1L
            "heute", "today" -> 0L
            "morgen", "tomorrow" -> 1L
            else -> return null
        }
        return base.plusDays(n).takeIf { it.year in 1600..9999 }
    }

    /** Confirm only a user-approved date for an existing event. Never overwrite a conflict. */
    @Synchronized fun confirmDate(event: String, date: String, asOf: String): Boolean {
        if (closed || event.length > 64 || event.encodeToByteArray().size > 64 || date.length > 10) return false
        val base = day(asOf) ?: return false
        val value = day(date) ?: relative(date.lowercase(), base) ?: return false
        val key = event.lowercase()
        if (nodes[key]?.kind != Kind.EVENT) return false
        dates[key]?.let { return it == value }
        dates[key] = value
        return true
    }

    @Synchronized fun removeDate(event: String): Boolean {
        if (closed || event.length > 64 || event.encodeToByteArray().size > 64) return false
        return dates.remove(event.lowercase()) != null
    }

    private fun temporal(q: String, asOf: String): Result? {
        val base = day(asOf) ?: return Result.Missing
        fun answer(value: String, path: String) = Result.Answer(value, "session/user/event/$path")
        val forms = listOf(Triple("wann findet ", " statt", "date"), Triple("when is ", "", "date"),
            Triple("zeitstatus von ", "", "status"), Triple("event status of ", "", "status"),
            Triple("wie viele tage bis ", "", "days"), Triple("how many days until ", "", "days"))
        for ((prefix, suffix, path) in forms) {
            if (!q.startsWith(prefix) || !q.endsWith(suffix)) continue
            val key = q.removePrefix(prefix).removeSuffix(suffix)
            val date = dates[key] ?: return Result.Missing
            if (path == "date") return answer(date.toString(), path)
            if (path == "days") {
                if (date < base) return Result.Missing
                return answer((date.toEpochDay() - base.toEpochDay()).toString(), path)
            }
            val labels = if (prefix == "zeitstatus von ") listOf("vergangen", "heute", "zukünftig")
                         else listOf("past", "today", "future")
            return answer(labels[if (date < base) 0 else if (date == base) 1 else 2], path)
        }
        for ((prefix, separator) in listOf("was kommt zuerst: " to " oder ", "which comes first: " to " or ")) {
            if (!q.startsWith(prefix)) continue
            val pair = q.removePrefix(prefix).split(separator)
            if (pair.size != 2) return Result.Missing
            val a = dates[pair[0]] ?: return Result.Missing
            val b = dates[pair[1]] ?: return Result.Missing
            if (a == b) return Result.Ambiguous
            val event = nodes[if (a < b) pair[0] else pair[1]] ?: return Result.Missing
            return answer(event.name, "first")
        }
        fun match(forms: List<Pair<String, String>>) = forms.firstOrNull {
            q.startsWith(it.first) && q.endsWith(it.second)
        }?.let { q.removePrefix(it.first).removeSuffix(it.second) }
        val person = match(listOf("welches ereignis besucht " to " als nächstes", "which event does " to " attend next"))
        val word = when (q) {
            "was findet gestern statt", "what happens yesterday", "what happened yesterday" -> "yesterday"
            "was findet heute statt", "what happens today" -> "today"
            "was findet morgen statt", "what happens tomorrow" -> "tomorrow"
            else -> null
        }
        val timeline = q == "ereignisse chronologisch" || q == "event timeline"
        if (person == null && word == null && !timeline && q != "nächstes ereignis" && q != "next event") return null
        val keys = if (person == null) nodes.filterValues { it.kind == Kind.EVENT }.keys
                   else edges.filter { it.from == person && it.relation == "attends" }.map { it.to }
        if (keys.isEmpty() || keys.any { it !in dates }) return Result.Missing
        if (timeline) {
            val rows = keys.map { dates.getValue(it).toString() + " " + nodes.getValue(it).name }
            return answer(rows.sorted().joinToString("\n"), "timeline")
        }
        val target = if (word != null) relative(word, base)
                     else keys.mapNotNull { dates[it] }.filter { it > base }.minOrNull()
        if (target == null) return Result.Missing
        val matches = keys.filter { dates[it] == target }
        if (matches.size > 1) return Result.Ambiguous
        val event = matches.firstOrNull()?.let { nodes[it] } ?: return Result.Missing
        val path = if (person != null) "attends/next" else if (word != null) "relative" else "next"
        return answer(event.name, path)
    }

    // Directed prerequisite -> dependent, weighted in whole calendar days.
    private val lags = mutableMapOf<Edge, Int>()

    private fun reachable(start: String, reverse: Boolean = false): Set<String> {
        val seen = mutableSetOf(start)
        val queue = mutableListOf(start)
        while (queue.isNotEmpty()) {
            val key = queue.removeAt(queue.lastIndex)
            for (edge in lags.keys) {
                if ((if (reverse) edge.to else edge.from) != key) continue
                val next = if (reverse) edge.from else edge.to
                if (seen.add(next)) queue.add(next)
            }
        }
        return seen
    }

    /** The caller confirms a necessary scheduling constraint, never an inferred cause. */
    @Synchronized fun confirmDependency(prerequisite: String, dependent: String, minimumDays: Int): Boolean {
        if (closed || prerequisite.encodeToByteArray().size > 64 || dependent.encodeToByteArray().size > 64 ||
            minimumDays !in 0..36500) return false
        val edge = Edge(prerequisite.lowercase(), "requires", dependent.lowercase())
        if (nodes[edge.from]?.kind != Kind.EVENT || nodes[edge.to]?.kind != Kind.EVENT) return false
        lags[edge]?.let { return it == minimumDays }
        if (edges.size + lags.size >= 24 || edge.from in reachable(edge.to)) return false
        lags[edge] = minimumDays
        return true
    }

    @Synchronized fun removeDependency(prerequisite: String, dependent: String): Boolean {
        if (closed || prerequisite.encodeToByteArray().size > 64 || dependent.encodeToByteArray().size > 64) return false
        return lags.remove(Edge(prerequisite.lowercase(), "requires", dependent.lowercase())) != null
    }

    @Synchronized fun simulateDelay(event: String, days: Int): Result {
        if (closed) return Result.Closed
        if (event.encodeToByteArray().size > 64) return Result.Missing
        return scenario(event.lowercase(), days)
    }

    class DelayOption(val event: String, val days: Int)
    enum class Criterion { TARGET, AFFECTED, TOTAL, PEAK }
    enum class Outcome { RECOMMENDED, TIE, TRADEOFF, INFEASIBLE, INVALID, MISSING, INCONSISTENT, CLOSED }
    class Score internal constructor(val option: DelayOption, val date: String, val eligible: Boolean,
                                     val target: Int, val affected: Int, val total: Int, val peak: Int) {
        fun value(criterion: Criterion): Int = when (criterion) {
            Criterion.TARGET -> target
            Criterion.AFFECTED -> affected
            Criterion.TOTAL -> total
            Criterion.PEAK -> peak
        }
    }
    class Evaluation internal constructor(val outcome: Outcome, val scores: List<Score> = emptyList(),
                                          val finalists: List<Int> = emptyList()) {
        val recommendation: Int? = if (outcome == Outcome.RECOMMENDED) finalists.single() else null
    }

    /** All criteria are minimized. Only prioritized mode assigns significance to their order. */
    @Synchronized fun evaluate(options: List<DelayOption>, target: String, criteria: List<Criterion>,
                               prioritized: Boolean = false, deadline: String? = null): Evaluation {
        if (closed) return Evaluation(Outcome.CLOSED)
        if (options.size !in 2..8 || criteria.size !in 1..4 || criteria.distinct().size != criteria.size ||
            target.length > 64 || target.encodeToByteArray().size > 64) return Evaluation(Outcome.INVALID)
        val limit = deadline?.let { day(it) ?: return Evaluation(Outcome.INVALID) }
        val goal = target.lowercase()
        val baseline = dates[goal] ?: return Evaluation(Outcome.MISSING)
        val relevant = reachable(goal, reverse = true)
        val scores = mutableListOf<Score>()
        for (option in options) {
            if (option.event.length > 64 || option.event.encodeToByteArray().size > 64 || option.days !in 0..36500)
                return Evaluation(Outcome.INVALID)
            val root = option.event.lowercase()
            if (nodes[root]?.kind != Kind.EVENT) return Evaluation(Outcome.MISSING)
            if (root !in relevant) return Evaluation(Outcome.INVALID)
            when (val result = project(root, option.days)) {
                Projection.Missing -> return Evaluation(Outcome.MISSING)
                Projection.Ambiguous -> return Evaluation(Outcome.INCONSISTENT)
                is Projection.Schedule -> {
                    val end = result.dates[goal] ?: return Evaluation(Outcome.MISSING)
                    val shifts = result.dates.map { (key, date) ->
                        (date.toEpochDay() - dates.getValue(key).toEpochDay()).toInt()
                    }.filter { it > 0 }
                    scores.add(Score(option, end.toString(), limit == null || end <= limit,
                        (end.toEpochDay() - baseline.toEpochDay()).toInt(), shifts.size, shifts.sum(), shifts.maxOrNull() ?: 0))
                }
            }
        }
        val eligible = scores.indices.filter { scores[it].eligible }
        fun beats(a: Int, b: Int): Boolean {
            var better = false
            for (key in criteria) {
                val x = scores[a].value(key)
                val y = scores[b].value(key)
                if (x == y) continue
                if (prioritized) return x < y
                if (x > y) return false
                better = true
            }
            return better
        }
        val winners = eligible.filter { i -> eligible.none { beats(it, i) } }
        val outcome = when {
            winners.isEmpty() -> Outcome.INFEASIBLE
            winners.size == 1 -> Outcome.RECOMMENDED
            winners.all { i -> criteria.all { scores[i].value(it) == scores[winners.first()].value(it) } } -> Outcome.TIE
            else -> Outcome.TRADEOFF
        }
        return Evaluation(outcome, scores, winners)
    }

    private sealed class Projection {
        object Missing : Projection()
        object Ambiguous : Projection()
        class Schedule(val dates: Map<String, LocalDate>) : Projection()
    }
    private fun scenario(root: String, days: Int): Result {
        if (days <= 0) return Result.Missing
        return when (val result = project(root, days)) {
            Projection.Missing -> Result.Missing
            Projection.Ambiguous -> Result.Ambiguous
            is Projection.Schedule -> {
                val rows = result.dates.map { (key, date) ->
                    dates.getValue(key).toString() + " -> " + date + " " + nodes.getValue(key).name
                }
                Result.Answer(rows.sorted().joinToString("\n"), "session/user/dependency/scenario")
            }
        }
    }

    private fun project(root: String, days: Int): Projection {
        if (days !in 0..36500 || nodes[root]?.kind != Kind.EVENT) return Projection.Missing
        val downstream = reachable(root)
        val needed = downstream.flatMap { reachable(it, reverse = true) }.toSet()
        if (needed.any { it !in dates }) return Projection.Missing
        val constraints = lags.filterKeys { it.to in needed }
        for ((edge, lag) in constraints) {
            if (dates.getValue(edge.to).toEpochDay() - dates.getValue(edge.from).toEpochDay() < lag)
                return Projection.Ambiguous
        }
        val projected = dates.toMutableMap()
        val shifted = dates.getValue(root).plusDays(days.toLong())
        if (shifted.year > 9999) return Projection.Missing
        projected[root] = shifted
        val remaining = downstream.toMutableSet()
        // Topological propagation. The latest prerequisite wins at a join.
        while (remaining.isNotEmpty()) {
            val ready = remaining.filter { key -> constraints.keys.none { it.to == key && it.from in remaining } }
            if (ready.isEmpty()) return Projection.Ambiguous
            for (key in ready) {
                for ((edge, lag) in constraints) {
                    if (edge.to != key) continue
                    val earliest = projected.getValue(edge.from).plusDays(lag.toLong())
                    if (earliest.year > 9999) return Projection.Missing
                    projected[key] = maxOf(projected.getValue(key), earliest)
                }
                remaining.remove(key)
            }
        }
        return Projection.Schedule(projected.filterKeys { it in downstream })
    }

    private fun dependencyQuery(q: String): Result? {
        val forms = listOf(Triple("was hängt von ", " ab", false), Triple("what depends on ", "", false),
            Triple("wovon hängt ", " ab", true), Triple("what does ", " depend on", true))
        for ((prefix, suffix, reverse) in forms) {
            if (!q.startsWith(prefix) || !q.endsWith(suffix)) continue
            val key = q.removePrefix(prefix).removeSuffix(suffix)
            val scope = reachable(key, reverse)
            val links = lags.mapNotNull { (edge, lag) ->
                if (edge.from !in scope || edge.to !in scope) null else
                    nodes.getValue(edge.from).name + " -> " + nodes.getValue(edge.to).name + " (+" + lag + "d)"
            }
            if (links.isEmpty()) return Result.Missing
            val path = if (reverse) "upstream" else "downstream"
            return Result.Answer(links.sorted().joinToString("\n"), "session/user/dependency/" + path)
        }
        val scenarios = listOf(Triple("was passiert, wenn sich ", " um ", " verzögert"),
            Triple("what if ", " is delayed by ", ""))
        for ((prefix, marker, suffix) in scenarios) {
            if (!q.startsWith(prefix) || !q.endsWith(suffix)) continue
            val pair = q.removePrefix(prefix).removeSuffix(suffix).split(marker)
            if (pair.size != 2) continue
            val tokens = pair[1].split(' ')
            val units = if (prefix == "what if ") listOf("day", "days") else listOf("tag", "tage")
            if (tokens.size != 2 || tokens[1] !in units || !tokens[0].matches(Regex("[0-9]{1,5}")))
                return Result.Missing
            return scenario(pair[0], tokens[0].toInt())
        }
        return null
    }

    fun routeDependencies(original: String): Result = dispatch(original, null, dependencies = true)

    fun route(original: String): Result = dispatch(original, null)
    fun route(original: String, asOf: String): Result = dispatch(original, asOf)

    @Synchronized private fun dispatch(original: String, asOf: String?, dependencies: Boolean = false): Result {
        if (closed) return Result.Closed
        val decision = GodaiRouter.route(original)
        if (decision !is GodaiRouter.Decision.Standard) return Result.Routed(decision)
        val q = original.replace(spaces, " ").trim().lowercase().trim { it in ".?!" }
        if (dependencies) dependencyQuery(q)?.let { return it }
        if (asOf != null) temporal(q, asOf)?.let { return it }
        val (prefix, suffix, path) = questions.lastOrNull { q.startsWith(it.first) && q.endsWith(it.second) }
            ?: return Result.Routed(decision)
        var key = q.removePrefix(prefix).removeSuffix(suffix)
        if (key !in nodes) return Result.Missing
        val inverse = mapOf("owner" to "owns", "employee" to "employer", "participant" to "attends")
        for (hop in path.split('/')) {
            val reverse = inverse[hop]
            val matches = edges.mapNotNull { edge ->
                if (reverse != null) {
                    if (edge.relation == reverse && edge.to == key) edge.from else null
                } else if (edge.relation == hop && edge.from == key) edge.to else null
            }
            if (matches.size > 1) return Result.Ambiguous
            key = matches.firstOrNull() ?: return Result.Missing
        }
        val value = nodes[key] ?: return Result.Missing
        return Result.Answer(value.name, "session/user/" + path)
    }
}
