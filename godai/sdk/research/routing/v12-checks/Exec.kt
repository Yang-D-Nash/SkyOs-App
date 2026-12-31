import de.skydown.godai.sdk.routing.*
import de.skydown.godai.sdk.routing.GodaiEmbeddingV12.Result
import de.skydown.godai.sdk.routing.GodaiRouter.Decision
import de.skydown.godai.sdk.routing.GodaiTopics.Step
import de.skydown.godai.sdk.routing.GodaiDialogue.Step as D

fun main() {
    val v5 = GodaiTopics()
    val v6 = GodaiEmbeddingV12()
    fun describe(step: Step) = when(step) {
        is Step.Switched -> "switch"
        Step.Closed -> "closed"
        is Step.Blocked -> "blocked"
        is Step.EntityResult -> "graph"
        is Step.Dialogue -> when(val d = step.step) {
            is D.Ask -> "ask"
            is D.Terminal -> if (d.decision is Decision.Command) "command" else "abstain"
            else -> error("unexpected step")
        }
    }
    generateSequence(::readlnOrNull).forEach { line ->
        val a = line.split('|')
        val text = a[2]
        val lang = GodaiClarifier.Language.valueOf(a[1].uppercase())
        fun ready(item: GodaiDialogue.Work, ref: GodaiContext.Reference?, depth: Int,
                  finish: (String?) -> Boolean): String {
            return when(val d = item.turn.decision) {
                is Decision.Standard -> {
                    check(d.original == text && finish(a[3]))
                    "standard|"+(ref?.text ?: "-")+"|"+depth
                }
                is Decision.Rule, is Decision.Fact -> { check(finish(null)); "strict" }
                else -> error("unexpected work")
            }
        }
        println(when(a[0]) {
            "scores" -> GodaiEmbeddingV12.learnedScores(text).joinToString(",")+"|"+(GodaiEmbeddingV12.learnedClass(text) ?: -1)
            "confidence" -> GodaiEmbeddingV12.confidence(text).name.lowercase()
            "encode" -> GodaiEmbeddingV12.encode(text)?.joinToString(",") ?: "-"
            "clear" -> { v5.clear(); v6.clear(); "ok" }
            "add" -> {
                check(v5.begin("New topic: "+text,lang) is Step.Switched)
                check((v6.begin("New topic: "+text,lang) as Result.Routed).step is Step.Switched)
                check(v5.setEmbeddedProfile(text,a[3]) && v6.setEmbeddedProfile(text,a[3]))
                "ok"
            }
            "v5" -> {
                val step = v5.beginEmbedded(text,lang)
                val d = (step as? Step.Dialogue)?.step
                val status = if (d is D.Ready) ready(d.work,d.work.turn.reference,0) { v5.finish(d.work,it) }
                    else describe(step)
                (v5.current ?: "-")+"|"+status
            }
            "v6", "trace" -> {
                val status = when(val r = v6.begin(text,lang)) {
                    is Result.Ready -> ready(r.item.work,r.item.reference,r.item.depth) { v6.finish(r.item,it) } + (if (a[0]=="trace" && r.item.resolvedByContext) "|context" else "")
                    is Result.Routed -> describe(r.step)
                    is Result.NeedsContext -> "clarify"
                }
                (v6.current ?: "-")+"|"+status
            }
            else -> error("bad action")
        })
    }
}
