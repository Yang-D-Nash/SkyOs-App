import Foundation
typealias C = GodaiClarifier
let sessions = [C(),C()]
var prompts: [String:C.Prompt] = [:]
var originals: [String:String] = [:]
while let line = readLine() {
 let a = line.components(separatedBy:"|")
 let session = sessions[Int(a[0])!]
 let result:C.Result
 let original:String
 switch a[1] {
 case "clear":session.clear();print("ok");continue
 case "close":session.close();print("ok");continue
 case "begin":original=a[4];result=session.begin(original,language:a[3]=="de" ? .de:.en)
 default:original=originals[a[3]]!;result=session.reply(prompts[a[3]]!,answer:a[4])
 }
 switch result {
 case .ask(let p):
    prompts[a[2]]=p; originals[a[2]]=original
    print([p.reason.rawValue,p.retry ? "retry":"first",p.question,p.labels.joined(separator:",")].joined(separator:"|"))
 case .selected(let i,let x):print(x.utf8.elementsEqual(original.utf8) ? "selected|"+i.rawValue:"changed")
 case .stale:print("stale")
 case .closed:print("closed")
 case .cancelled:print("cancelled")
 case .routed(let m):
    switch m.analysis.decision {
    case .standard(let x):print(x.utf8.elementsEqual(original.utf8) ? "standard|"+m.analysis.intent.rawValue+"|"+m.orderedIntents.map{$0.rawValue}.joined(separator:","):"changed")
    case .command:print("command")
    case .abstain:print("abstain")
    case .fact(let a):print("fact|"+a.text)
    case .rule(let a):print("rule|"+a.text)
    }
 }
}
