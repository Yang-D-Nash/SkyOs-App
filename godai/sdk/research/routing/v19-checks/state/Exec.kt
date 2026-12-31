import de.skydown.godai.sdk.routing.*
import de.skydown.godai.sdk.routing.GodaiEmbeddingV19.Result
import de.skydown.godai.sdk.routing.GodaiRouter.Decision
import de.skydown.godai.sdk.routing.GodaiTopics.Step
import de.skydown.godai.sdk.routing.GodaiDialogue.Step as D

fun main() {
    val sessions = listOf(GodaiEmbeddingV19(), GodaiEmbeddingV19())
    val items = mutableMapOf<String,GodaiEmbeddingV19.Request>()
    val prompts = mutableMapOf<String,GodaiClarifier.Prompt>()
    fun describe(result: Result, id: String): String = when (result) {
        is Result.Ready -> {
            val item = result.item
            items[id] = item
            when (val d = item.work.turn.decision) {
                is Decision.Standard -> listOf("ready",item.depth,item.reference?.text ?: "-",d.original,
                    item.vector?.joinToString(",") ?: "-").joinToString("|")
                is Decision.Fact -> d.answer.text
                is Decision.Rule -> d.answer.text
                else -> error("invalid work")
            }
        }
        is Result.NeedsContext -> "clarify"
        is Result.Routed -> when(val t = result.step) {
            is Step.Switched -> "switch"
            is Step.Blocked -> "blocked"
            Step.Closed -> "closed"
            is Step.EntityResult -> "graph"
            is Step.Dialogue -> when(val d = t.step) {
                is D.Ask -> { prompts[id]=d.prompt; "ask" }
                D.Stale -> "stale"
                D.Cancelled -> "cancelled"
                is D.Terminal -> when(d.decision) {
                    is Decision.Command -> "command"
                    is Decision.Abstain -> "abstain"
                    else -> error("bad terminal")
                }
                else -> error("bad dialogue")
            }
        }
    }
    generateSequence(::readlnOrNull).forEach { line ->
        val a = line.split('|')
        val s = sessions[a[0].toInt()]
        val output = when (a[1]) {
            "reason" -> {
                val lang = GodaiClarifier.Language.valueOf(a[4].uppercase())
                val reason = (s.begin(a[3],lang) as Result.NeedsContext).reason
                reason.name.lowercase()+"|"+reason.prompt(lang)
            }
            "ask" -> describe(s.begin(a[3],GodaiClarifier.Language.valueOf(a[4].uppercase())),a[2])
            "reply" -> describe(s.reply(prompts.getValue(a[2]),a[3]),a[2])
            "profile" -> s.setEmbeddedProfile(a[2],a[3]).toString()
            "finish" -> s.finish(items.getValue(a[2]),a.getOrNull(3)).toString()
            "cancel" -> s.cancel(items.getValue(a[2])).toString()
            "forget" -> s.forget(a[2]).toString()
            "clear" -> { s.clear(); "ok" }
            "close" -> { s.close(); "ok" }
            else -> error("unknown operation")
        }
        println((s.current ?: "-")+"|"+output)
    }
}
