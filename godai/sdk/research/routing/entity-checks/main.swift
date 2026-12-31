import Foundation
typealias G = GodaiEntityGraph
let graphs = [G(), G()]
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
 case "unlink": print(g.unlink(a[2]))
 case "forget": print(g.forget(a[2]))
 case "clear": g.clear();print("ok")
 case "close": g.close();print("ok")
 case "route":
    switch g.route(a[2]) {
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
 default:fatalError()
 }
}
