import de.skydown.godai.sdk.routing.GodaiContext
import de.skydown.godai.sdk.routing.GodaiRouter.Decision
import kotlin.concurrent.thread
fun main(){
 val sessions=listOf(GodaiContext(compression=true),GodaiContext())
 val tickets=mutableMapOf<String,GodaiContext.Turn>()
 generateSequence(::readlnOrNull).forEach { line ->
 val a=line.split('|')
 val session=sessions[a[0].toInt()]
 println(when(a[1]){
 "begin" -> {
 val t=session.begin(a[3])
 tickets[a[2]]=t
 when(val d=t.decision){
 is Decision.Standard -> if(d.original!=a[3]) "changed" else t.reference?.let { "ref "+it.text+"|"+it.source+"|"+it.revision } ?: "free"
 is Decision.Command -> "command"
 is Decision.Rule -> "rule "+d.answer.text
 is Decision.Fact -> "fact "+d.answer.text+" "+d.answer.source+" "+d.answer.revision
 is Decision.Abstain -> ("stop "+d.status+" "+d.evidence).lowercase().replace("_","")
 }
 }
 "finish" -> session.finish(tickets.getValue(a[2]),a.getOrNull(3)).toString()
 "clear" -> {session.clear();session.count.toString()}
 "close" -> {session.close();session.count.toString()}
 "stats" -> session.usage.let { it.turns.toString()+","+it.originalBytes+","+it.storedBytes }
 "count" -> session.count.toString()
 "cancel" -> {session.cancel(tickets.getValue(a[2]));session.count.toString()}
 "race" -> {
 val t=session.begin("write a short poem")
 List(32){thread {session.finish(t,"ok")}}.forEach{it.join()}
 session.count.toString()
 }
 else -> error("bad")
 })
 }
}
