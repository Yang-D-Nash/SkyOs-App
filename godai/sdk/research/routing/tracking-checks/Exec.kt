import de.skydown.godai.sdk.routing.*
import de.skydown.godai.sdk.routing.GodaiDialogue.Step
import de.skydown.godai.sdk.routing.GodaiRouter.Decision

import de.skydown.godai.sdk.routing.GodaiTopics.Step as T
import de.skydown.godai.sdk.routing.GodaiCoreference.Result as R
import de.skydown.godai.sdk.routing.GodaiEntityGraph.Result as G

fun main() {
    val sessions = listOf(GodaiTopics(), GodaiTopics())
    val prompts = mutableMapOf<String,GodaiClarifier.Prompt>()
    val jobs = mutableMapOf<String,GodaiDialogue.Work>()
    fun dialogue(step: Step, key: String): String = when (step) {
        is Step.Ask -> {
            prompts[key] = step.prompt
            if (step.prompt.retry) "retry" else "ask"
        }
        is Step.Ready -> {
            val w = step.work
            jobs[key] = w
            when (val d = w.turn.decision) {
                is Decision.Fact -> "fact|" + d.answer.text
                is Decision.Rule -> "rule|" + d.answer.text
                is Decision.Standard -> w.turn.reference?.let { "ref|" + it.text + "|" + it.source }
                    ?: (w.intents.joinToString(","){ it.name.lowercase() } + "|" + d.original)
                else -> error("invalid work")
            }
        }
        is Step.Terminal -> when (step.decision) {
            is Decision.Command -> "command"
            is Decision.Abstain -> "abstain"
            else -> error("invalid terminal")
        }
        Step.Stale -> "stale"
        Step.Closed -> "closed"
        Step.Cancelled -> "cancelled"
    }
    val proposals = mutableMapOf<String, GodaiEntityGraph.Proposal?>()
    val choices = mutableMapOf<String, GodaiCoreference.Choice>()
    fun describe(step: T, key: String): String = when (step) {
        is T.Switched -> "switch|" + step.name
        is T.Blocked -> step.problem.name.lowercase()
        T.Closed -> "closed"
        is T.Dialogue -> dialogue(step.step, key)
        is T.EntityResult -> when (val r = step.result) {
            is R.Ask -> { choices[key] = r.choice; r.choice.names.joinToString(",") }
            R.Stale -> "stale"
            is R.Graph -> when (val g = r.result) {
                G.Missing -> "missing"
                G.Ambiguous -> "ambiguous"
                is G.Answer -> g.text + "|" + g.path
                else -> error("invalid reference")
            }
        }
    }
    generateSequence(::readlnOrNull).forEach { line ->
        val a = line.split('|')
        val s = sessions[a[0].toInt()]
        val result = when (a[1]) {
            "begin" -> describe(s.begin(a[3], GodaiClarifier.Language.valueOf(a[2].uppercase())), a[4])
            "profile" -> {
                val groups = if (a[3].isEmpty()) emptyList() else a[3].split(';').map { it.split(',') }
                val vector = a[5].split(',').filter { it.isNotEmpty() }.map { it.toDouble() }
                s.setProfile(a[2], groups, a[4], vector).toString()
            }
            "semantic" -> {
                val vector = a[5].split(',').filter { it.isNotEmpty() }.map { it.toDouble() }
                describe(s.beginSemantic(a[3], GodaiClarifier.Language.DE, a[2], vector),a[4])
            }
            "auto" -> describe(s.beginAutomatic(a[3], GodaiClarifier.Language.valueOf(a[2].uppercase())), a[4])
            "reply" -> describe(s.reply(prompts.getValue(a[2]), a[3]), a[4])
            "finish" -> s.finish(jobs.getValue(a[2]), a.getOrNull(3)).toString()
            "cancel" -> s.cancel(jobs.getValue(a[2])).toString()
            "race" -> {
                val work = jobs.getValue(a[2])
                val count = java.util.concurrent.atomic.AtomicInteger()
                val start = java.util.concurrent.CountDownLatch(1)
                val threads = List(32) {
                    kotlin.concurrent.thread {
                        start.await()
                        if (s.finish(work, "once")) count.incrementAndGet()
                    }
                }
                start.countDown()
                threads.forEach { it.join() }
                count.get().toString()
            }
            "forget" -> s.forget(a[2]).toString()
            "list" -> s.names.joinToString(",")
            "suggest" -> { proposals[a[2]] = s.suggest(a[3]); (proposals[a[2]] != null).toString() }
            "confirm" -> s.confirm(proposals[a[2]]!!).toString()
            "select" -> s.selectEntities(a[2].split(',')).toString()
            "choose" -> describe(s.choose(choices.getValue(a[2]), a[3]), a[2])
            "clear" -> { s.clear(); "ok" }
            "close" -> { s.close(); "ok" }
            else -> error("unknown action")
        }
        println((s.current ?: "-") + "|" + result)
    }
}
