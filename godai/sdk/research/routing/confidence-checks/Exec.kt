import de.skydown.godai.sdk.routing.GodaiConfidence as C
import de.skydown.godai.sdk.routing.GodaiConfidence.Calibration
import de.skydown.godai.sdk.routing.GodaiEntityGraph
import de.skydown.godai.sdk.routing.GodaiEntityGraph.Criterion
import de.skydown.godai.sdk.routing.GodaiEntityGraph.DelayOption
import de.skydown.godai.sdk.routing.GodaiContext
import de.skydown.godai.sdk.routing.GodaiRouter
fun main(){
 val g=GodaiEntityGraph()
 val context=GodaiContext(true,true)
 generateSequence(::readlnOrNull).forEach { line ->
 val a=line.split('|')
 println(when(a[0]){
 "fit" -> {
 val m=GodaiRouter.analyzeMultiple(a[1])
 if(m.analysis.decision is GodaiRouter.Decision.Standard && m.orderedIntents.isEmpty()) m.analysis.intent.name.lowercase() else "-"
 }
 "lab","custom" -> {
 val m=GodaiRouter.analyzeMultiple(a[1])
 val profile=if(a[0]=="lab") C.lab else Calibration(mapOf(m.analysis.intent to Calibration.Count(a[2].toInt(),a[3].toInt())))
 val score=profile.estimate(m)
 listOf(m.analysis.intent.name.lowercase(),C.assess(m.analysis.decision).name.lowercase(),score?.let{listOf(it.correct,it.total,it.probability).joinToString(",")} ?: "-").joinToString("|")
 }
 "route" -> C.assess(GodaiRouter.route(a[1])).name.lowercase()
 "set" -> context.remember(GodaiContext.Field.TITLE,a[1]).toString()
 "context" -> C.assess(context.begin(a[1])).name.lowercase()
 "memory" -> context.finish(context.begin("Hello"),a[1]).toString()
 "graph" -> C.assess(g.route(a[1])).name.lowercase()
 "add" -> (g.suggest(a[1])?.let{g.confirm(it)} ?: false).toString()
 "date" -> g.confirmDate(a[1],a[2],"2028-01-01").toString()
 "delay" -> C.assess(g.simulateDelay("A",1)).name.lowercase()
 "link" -> g.confirmDependency("A","B",a[1].toInt()).toString()
 "remove" -> g.removeDate(a[1]).toString()
 "close" -> {g.close();"ok"}
 "eval" -> C.assess(g.evaluate(listOf(DelayOption("A",a[1].toInt()),DelayOption("B",a[2].toInt())),"B",
 listOf(Criterion.TARGET,Criterion.PEAK),deadline=a[3].takeUnless{it=="-"})).name.lowercase()
 else -> error("bad")
 })
 }
}
