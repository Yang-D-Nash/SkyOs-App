import Foundation
var sessions = [GodaiContext(compression:true,semanticMemory:true,graph:true),GodaiContext(compression:false,semanticMemory:true,graph:true),GodaiContext(compression:false,semanticMemory:true),GodaiContext(compression:false,semanticMemory:false,graph:true)]
var tickets: [String:GodaiContext.Turn] = [:]
while let line = readLine() {
 let a = line.components(separatedBy:"|")
 let session = sessions[Int(a[0])!]
 switch a[1] {
 case "role": print(session.rememberRole(character:a[2],role:a[3]))
 case "remove": print(session.forgetRole(character:a[2]))
 case "set": print(session.remember(GodaiContext.Field(rawValue:a[2])!,value:a[3]))
 case "forget": print(session.forget(GodaiContext.Field(rawValue:a[2])!))
 case "suggest": if let v=session.suggest(a[2]) {print(v.field.rawValue+"="+v.value)} else {print("-")}
 case "usage": let u=session.usage;print([u.turns,u.fieldCount,u.priorityBytes,u.storedBytes].map(String.init).joined(separator:","))
 case "begin":
    let t = session.begin(a[3])
    tickets[a[2]] = t
    switch t.decision {
    case .standard(let original):
        if original.utf8.elementsEqual(a[3].utf8) {
            if let ref = t.reference {print("ref",ref.text+"|"+ref.source+"|"+ref.revision)}
            else {print("free")}
        } else {print("changed")}
    case .command: print("command")
    case .rule(let v): print("rule",v.text)
    case .fact(let v): print("fact",v.text,v.source,v.revision)
    case .abstain(let s,let e): print("stop \(s) \(e)".lowercased())
    }
 case "finish": print(session.finish(tickets[a[2]]!,answer:a.count == 4 ? a[3] : nil))
 case "clear":session.clear();print(session.count)
 case "close":session.close();print(session.count)
 case "stats": let m=session.usage;print("\(m.turns),\(m.originalBytes),\(m.storedBytes)")
 case "count":print(session.count)
 case "cancel": session.cancel(tickets[a[2]]!);print(session.count)
 case "race":
    let t = session.begin("write a short poem")
    DispatchQueue.concurrentPerform(iterations:32) { _ in session.finish(t,answer:"ok") }
    print(session.count)
 default:fatalError()
 }
}
