import Foundation
typealias G = GodaiEntityGraph
let graphs = [G(), G()]
var tickets: [String:G.Proposal] = [:]
while let line = readLine() {
 let a = line.components(separatedBy:"|")
 let g = graphs[Int(a[0])!]
 switch a[1] {
 case "compare":
    let criteria = a[3].split(separator:",").map { G.Criterion(rawValue:String($0))! }
    let options = a.dropFirst(6).map { raw -> G.DelayOption in
        let pair = raw.components(separatedBy:":")
        return G.DelayOption(event:pair[0], days:Int(pair[1])!)
    }
    let result = g.evaluate(options,target:a[2],criteria:criteria,prioritized:a[4]=="1",deadline:a[5]=="-" ? nil : a[5])
    var parts = [result.outcome.rawValue,result.finalists.map { String($0) }.joined(separator:","),String(result.recommendation ?? -1)]
    for s in result.scores {
        let measures = [s.target,s.affected,s.total,s.peak].map { String($0) }.joined(separator:",")
        parts.append(s.date + "," + (s.eligible ? "1" : "0") + "," + measures)
    }
    print(parts.joined(separator:"|"))
 case "suggest":
    let p = g.suggest(a[3])
    tickets[a[2]] = p
    if let p {print([p.subject.kind.rawValue,p.subject.name,p.relation ?? "-",p.target?.kind.rawValue ?? "-",p.target?.name ?? "-"].joined(separator:"|"))} else {print("-")}
 case "confirm": print(g.confirm(tickets[a[2]]!))
 case "unlink": print(g.unlink(a[2]))
 case "forget": print(g.forget(a[2]))
 case "clear": g.clear();print("ok")
 case "close": g.close();print("ok")
 case "date": print(g.confirmDate(event:a[2],date:a[3],asOf:a[4]))
 case "remove": print(g.removeDate(event:a[2]))
 case "depends":print(g.confirmDependency(prerequisite:a[2],dependent:a[3],minimumDays:Int(a[4])!))
 case "drop":print(g.removeDependency(prerequisite:a[2],dependent:a[3]))
 case "route","query","delay":
    let result: G.Result
    if a[1] == "query" { result = g.routeDependencies(a[2]) }
    else if a[1] == "delay" { result = g.simulateDelay(event:a[2],days:Int(a[3])!) }
    else { result = a.count == 4 ? g.route(a[2],asOf:a[3]) : g.route(a[2]) }
    switch result {
    case .missing:print("missing")
    case .ambiguous:print("ambiguous")
    case .closed:print("closed")
    case .answer(let v,let p):print(v.replacingOccurrences(of:"\n",with:"~")+"|"+p)
    case .routed(let d):
      switch d {
      case .command:print("command")
      case .standard(let v):print(v.utf8.elementsEqual(a[2].utf8) ? "standard":"changed")
      case .fact(let v):print(v.text)
      case .rule(let v):print(v.text)
      case .abstain:print("abstain")
      }
    }
 default:fatalError()
 }
}
