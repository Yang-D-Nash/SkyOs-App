import de.skydown.godai.sdk.routing.*

fun main() {
    val session = GodaiTopics()
    generateSequence(::readlnOrNull).forEach { line ->
        val a = line.split('|')
        println(when (a[0]) {
            "encode" -> GodaiLocalEmbedding.encode(a[1])?.joinToString(",") ?: "-"
            "clear" -> { session.clear(); "ok" }
            "add" -> {
                check(session.begin("New topic: " + a[1], GodaiClarifier.Language.EN) is GodaiTopics.Step.Switched)
                check(session.setEmbeddedProfile(a[1], a[2]))
                "ok"
            }
            "ask" -> {
                session.beginEmbedded(a[2], GodaiClarifier.Language.valueOf(a[1].uppercase()))
                session.current ?: "-"
            }
            else -> error("unknown operation")
        })
    }
}
