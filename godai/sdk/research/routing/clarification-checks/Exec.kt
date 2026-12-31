import de.skydown.godai.sdk.routing.GodaiClarifier
import de.skydown.godai.sdk.routing.GodaiClarifier.Result
import de.skydown.godai.sdk.routing.GodaiRouter.Decision
fun main(){
 val sessions=listOf(GodaiClarifier(),GodaiClarifier())
 val prompts=mutableMapOf<String,GodaiClarifier.Prompt>()
 val originals=mutableMapOf<String,String>()
 generateSequence(::readlnOrNull).forEach { line ->
 val a=line.split('|')
 val session=sessions[a[0].toInt()]
 if(a[1]=="clear"||a[1]=="close"){
 if(a[1]=="clear") session.clear() else session.close()
 println("ok");return@forEach
 }
 val original=if(a[1]=="begin") a[4] else originals.getValue(a[3])
 val result=if(a[1]=="begin") session.begin(original,GodaiClarifier.Language.valueOf(a[3].uppercase()))
            else session.reply(prompts.getValue(a[3]),a[4])
 println(when(result){
 is Result.Ask -> {
 val p=result.prompt
 prompts[a[2]]=p; originals[a[2]]=original
 listOf(p.reason.name.lowercase(),if(p.retry)"retry" else "first",p.question,p.labels.joinToString(",")).joinToString("|")
 }
 is Result.Selected -> if(result.original==original)"selected|"+result.intent.name.lowercase() else "changed"
 Result.Cancelled -> "cancelled"
 Result.Closed -> "closed"
 Result.Stale -> "stale"
 is Result.Routed -> when(val d=result.request.analysis.decision){
 is Decision.Standard -> if(d.original==original)"standard|"+result.request.analysis.intent.name.lowercase()+"|"+result.request.orderedIntents.joinToString(","){it.name.lowercase()} else "changed"
 is Decision.Rule -> "rule|"+d.answer.text
 is Decision.Fact -> "fact|"+d.answer.text
 is Decision.Command -> "command"
 is Decision.Abstain -> "abstain"
 }
 })
 }
}
