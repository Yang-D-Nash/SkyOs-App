import de.skydown.godai.sdk.routing.GodaiCoreference as C
import de.skydown.godai.sdk.routing.GodaiEntityGraph as G
import de.skydown.godai.sdk.routing.GodaiEntityGraph.Result
import de.skydown.godai.sdk.routing.GodaiRouter.Decision
fun main(){
 val graphs=listOf(C(),C())
 val choices=mutableMapOf<String,C.Choice>()
 val tickets=mutableMapOf<String,G.Proposal>()
 generateSequence(::readlnOrNull).forEach { line ->
 val a=line.split('|')
 val g=graphs[a[0].toInt()]
 println(when(a[1]){
 "suggest" -> {
 val p=g.suggest(a[3])
 tickets.remove(a[2])
 if(p==null) "-" else {
 tickets[a[2]]=p
 listOf(p.subject.kind.name.lowercase(),p.subject.name,p.relation?:"-",p.target?.kind?.name?.lowercase()?:"-",p.target?.name?:"-").joinToString("|")
 }}
 "confirm" -> g.confirm(tickets.getValue(a[2])).toString()
 "select" -> g.select(a[2].split(',')).toString()
 "forget" -> g.forget(a[2]).toString()
 "clear" -> {g.clear();"ok"}
 "close" -> {g.close();"ok"}
 "route","choose" -> when(val step=if(a[1]=="route") g.route(a[2]) else g.choose(choices.getValue(a[3]),a[2])){
 is C.Result.Ask -> {
 choices[a[3]]=step.choice
 step.choice.question+"|"+step.choice.names.joinToString(",")
 }
 C.Result.Stale -> "stale"
 is C.Result.Graph -> when(val r=step.result){
 Result.Missing -> "missing"
 Result.Ambiguous -> "ambiguous"
 Result.Closed -> "closed"
 is Result.Answer -> r.text+"|"+r.path
 is Result.Routed -> when(val d=r.decision){
 is Decision.Command -> "command"
 is Decision.Standard -> if(d.original==a[2]) "standard" else "changed"
 is Decision.Rule -> d.answer.text
 is Decision.Fact -> d.answer.text
 is Decision.Abstain -> "abstain"
 }}
 }
 else -> error("bad")
 })
 }
}
