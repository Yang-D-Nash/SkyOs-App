import Foundation
typealias G = GodaiEntityGraph
let graphs = [GodaiCoreference(), GodaiCoreference()]
var choices: [String:GodaiCoreference.Choice] = [:]
var tickets: [String:G.Proposal] = [:]
while let line = readLine() {
 let a = line.components(separatedBy:"|")
 let g = graphs[Int(a[0])!]
 switch a[1] {
 case "suggest":
    let p = g.suggest(a[3])
    tickets[a[2]] = p
    if let p {print([p.subject.kind.rawValue,p.subject.name,p.relation ?? "-",p.target?.kind.rawValue ?? "-",p.target?.name ?? "-"].joined(separator:"|"))} else {print("-")}
 case "confirm": print(g.confirm(tickets[a[2]]!))
 case "select": print(g.select(a[2].components(separatedBy:",")))
 case "forget": print(g.forget(a[2]))
 case "clear": g.clear();print("ok")
 case "close": g.close();print("ok")
 case "route", "choose":
    let result = a[1] == "route" ? g.route(a[2]) : g.choose(choices[a[3]]!, name:a[2])
    switch result {
    case .ask(let c):
        choices[a[3]] = c
        print(c.question + "|" + c.names.joined(separator:","))
    case .stale: print("stale")
    case .graph(let answer):
      switch answer {
    case .missing:print("missing")
    case .ambiguous:print("ambiguous")
    case .closed:print("closed")
    case .answer(let v,let p):print(v+"|"+p)
    case .routed(let d):
      switch d {
      case .command:print("command")
      case .standard(let v):print(v.utf8.elementsEqual(a[2].utf8) ? "standard":"changed")
      case .fact(let v):print(v.text)
      case .rule(let v):print(v.text)
      case .abstain:print("abstain")
      }
    }
    }
 default:fatalError()
 }
}
