import de.skydown.godai.sdk.routing.*
import de.skydown.godai.sdk.routing.GodaiDialogue.Step
import de.skydown.godai.sdk.routing.GodaiTopics.Step as T
import de.skydown.godai.sdk.routing.GodaiRouter.Decision

fun main() {
    val sessions = listOf(GodaiTopics(), GodaiTopics())
    var work: GodaiDialogue.Work? = null
    generateSequence(::readlnOrNull).forEach { line ->
        val a = line.split('|')
        val s = sessions[a[0].toInt()]
        val result = when (a[1]) {
            "encode" -> GodaiLocalEmbedding.encode(a[2])?.joinToString(",") ?: "none"
            "profile" -> s.setEmbeddedProfile(a[2], a[3]).toString()
            "finish" -> s.finish(work!!, a[2]).toString()
            "forget" -> s.forget(a[2]).toString()
            "clear" -> { s.clear(); "ok" }
            "close" -> { s.close(); "ok" }
            "ask" -> when (val t = s.beginEmbedded(a[2], GodaiClarifier.Language.DE)) {
                is T.Switched -> "switch"
                T.Closed -> "closed"
                is T.Blocked -> t.problem.name.lowercase()
                is T.Dialogue -> when (val d = t.step) {
                    is Step.Ready -> {
                        work = d.work
                        when (val v = d.work.turn.decision) {
                            is Decision.Standard -> {
                                check(v.original == a[2])
                                d.work.turn.reference?.text ?: "standard"
                            }
                            is Decision.Rule -> v.answer.text
                            is Decision.Fact -> v.answer.text
                            else -> error("invalid work")
                        }
                    }
                    is Step.Terminal -> when (d.decision) {
                        is Decision.Command -> "command"
                        is Decision.Abstain -> "abstain"
                        else -> error("invalid terminal")
                    }
                    else -> error("unexpected dialogue")
                }
                else -> error("unexpected reference")
            }
            else -> error("bad action")
        }
        println((s.current ?: "-") + "|" + result)
    }
}
