import Foundation
typealias C = GodaiConfidence
typealias G = GodaiEntityGraph
let g = G()
let context = GodaiContext(compression:true,semanticMemory:true)
while let line = readLine() {
 let a = line.components(separatedBy:"|")
 switch a[0] {
 case "fit":
    let m = GodaiRouter.analyzeMultiple(a[1])
    if case .standard = m.analysis.decision, m.orderedIntents.isEmpty { print(m.analysis.intent.rawValue) }
    else { print("-") }
 case "lab","custom":
    let m = GodaiRouter.analyzeMultiple(a[1])
    let profile = a[0] == "lab" ? C.lab : C.Calibration(counts:[m.analysis.intent:.init(correct:Int(a[2])!,total:Int(a[3])!)])
    let score = profile.estimate(m)
    print([m.analysis.intent.rawValue,C.assess(m.analysis.decision).rawValue,score.map { "\($0.correct),\($0.total),\($0.probability)" } ?? "-"].joined(separator:"|"))
 case "route":print(C.assess(GodaiRouter.route(a[1])).rawValue)
 case "set":print(context.remember(.title,value:a[1]))
 case "context":print(C.assess(context.begin(a[1])).rawValue)
 case "memory":print(context.finish(context.begin("Hello"),answer:a[1]))
 case "graph":print(C.assess(g.route(a[1])).rawValue)
 case "add": print(g.suggest(a[1]).map { g.confirm($0) } ?? false)
 case "date":print(g.confirmDate(event:a[1],date:a[2],asOf:"2028-01-01"))
 case "delay":print(C.assess(g.simulateDelay(event:"A",days:1)).rawValue)
 case "link":print(g.confirmDependency(prerequisite:"A",dependent:"B",minimumDays:Int(a[1])!))
 case "remove":print(g.removeDate(event:a[1]))
 case "close":g.close();print("ok")
 case "eval":
    let opts = [G.DelayOption(event:"A",days:Int(a[1])!),G.DelayOption(event:"B",days:Int(a[2])!)]
    print(C.assess(g.evaluate(opts,target:"B",criteria:[.target,.peak],deadline:a[3]=="-" ? nil : a[3])).rawValue)
 default:fatalError()
 }
}
