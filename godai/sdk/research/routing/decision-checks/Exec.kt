import de.skydown.godai.sdk.routing.GodaiEntityGraph.Criterion
import de.skydown.godai.sdk.routing.GodaiEntityGraph.DelayOption
import de.skydown.godai.sdk.routing.GodaiEntityGraph as G
import de.skydown.godai.sdk.routing.GodaiEntityGraph.Result
import de.skydown.godai.sdk.routing.GodaiRouter.Decision
fun main(){
 val graphs=listOf(G(),G())
 val tickets=mutableMapOf<String,G.Proposal>()
 generateSequence(::readlnOrNull).forEach { line ->
 val a=line.split('|')
 val g=graphs[a[0].toInt()]
 println(when(a[1]){
 "compare" -> {
    val criteria=a[3].split(",").filter{it.isNotEmpty()}.map{Criterion.valueOf(it.uppercase())}
    val options=a.drop(6).map{val pair=it.split(":");DelayOption(pair[0],pair[1].toInt())}
    val e=g.evaluate(options,a[2],criteria,a[4]=="1",a[5].takeUnless{it=="-"})
    val parts=mutableListOf(e.outcome.name.lowercase(),e.finalists.joinToString(","),(e.recommendation?:-1).toString())
    for(s in e.scores) parts.add(listOf(s.date,if(s.eligible)1 else 0,s.target,s.affected,s.total,s.peak).joinToString(","))
    parts.joinToString("|")
 }
 "suggest" -> {
 val p=g.suggest(a[3])
 tickets.remove(a[2])
 if(p==null) "-" else {
 tickets[a[2]]=p
 listOf(p.subject.kind.name.lowercase(),p.subject.name,p.relation?:"-",p.target?.kind?.name?.lowercase()?:"-",p.target?.name?:"-").joinToString("|")
 }}
 "confirm" -> g.confirm(tickets.getValue(a[2])).toString()
 "unlink" -> g.unlink(a[2]).toString()
 "forget" -> g.forget(a[2]).toString()
 "clear" -> {g.clear();"ok"}
 "close" -> {g.close();"ok"}
 "date" -> g.confirmDate(a[2],a[3],a[4]).toString()
 "remove" -> g.removeDate(a[2]).toString()
 "depends" -> g.confirmDependency(a[2],a[3],a[4].toInt()).toString()
 "drop" -> g.removeDependency(a[2],a[3]).toString()
 "route","query","delay" -> when(val r=when(a[1]){
 "query" -> g.routeDependencies(a[2])
 "delay" -> g.simulateDelay(a[2],a[3].toInt())
 else -> if(a.size==4) g.route(a[2],a[3]) else g.route(a[2])
 }){
 Result.Missing -> "missing"
 Result.Ambiguous -> "ambiguous"
 Result.Closed -> "closed"
 is Result.Answer -> r.text.replace("\n","~")+"|"+r.path
 is Result.Routed -> when(val d=r.decision){
 is Decision.Command -> "command"
 is Decision.Standard -> if(d.original==a[2]) "standard" else "changed"
 is Decision.Rule -> d.answer.text
 is Decision.Fact -> d.answer.text
 is Decision.Abstain -> "abstain"
 }}
 else -> error("bad")
 })
 }
}
