import de.skydown.godai.sdk.routing.*
import de.skydown.godai.sdk.routing.GodaiDialogue.Step
import de.skydown.godai.sdk.routing.GodaiRouter.Decision

fun main() {
    val sessions = listOf(GodaiDialogue(), GodaiDialogue())
    val prompts = mutableMapOf<String,GodaiClarifier.Prompt>()
    val jobs = mutableMapOf<String,GodaiDialogue.Work>()
    fun describe(step: Step, key: String): String = when (step) {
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
    generateSequence(::readlnOrNull).forEach { line ->
        val a = line.split('|')
        val s = sessions[a[0].toInt()]
        val result = when (a[1]) {
            "begin" -> describe(s.begin(a[3], GodaiClarifier.Language.valueOf(a[2].uppercase())), a[4])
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
            "clear" -> { s.clear(); "ok" }
            "close" -> { s.close(); "ok" }
            else -> error("unknown action")
        }
        println(s.phase.name.lowercase() + "|" + result)
    }
}
