import Foundation
let v5 = GodaiTopics()
let v6 = GodaiEmbeddingV15()
func run(_ a: [String]) -> String {
    let lang: GodaiClarifier.Language = a[1] == "de" ? .de : .en
    let text = a[2]
    func describe(_ step: GodaiTopics.Step) -> String {
        switch step {
        case .switched: return "switch"
        case .closed: return "closed"
        case .blocked: return "blocked"
        case .reference: return "graph"
        case .dialogue(.ask): return "ask"
        case .dialogue(.terminal(.command)): return "command"
        case .dialogue(.terminal(.abstain)): return "abstain"
        default: fatalError()
        }
    }
    func ready(_ item: GodaiDialogue.Work, _ ref: GodaiContext.Reference?, _ depth: Int,
               _ finish: (String?) -> Bool) -> String {
        switch item.turn.decision {
        case .standard(let original):
            precondition(original.utf8.elementsEqual(text.utf8))
            precondition(finish(a[3]))
            return "standard|\(ref?.text ?? "-")|\(depth)"
        case .rule, .fact:
            precondition(finish(nil))
            return "strict"
        default: fatalError()
        }
    }
    switch a[0] {
    case "scores": return GodaiEmbeddingV15.learnedScores(text).map(String.init).joined(separator:",") + "|" + String(GodaiEmbeddingV15.learnedClass(text) ?? -1)
    case "confidence": return GodaiEmbeddingV15.confidence(text).rawValue
    case "encode": return GodaiEmbeddingV15.encode(text)?.map { String($0) }.joined(separator:",") ?? "-"
    case "clear": v5.clear(); v6.clear(); return "ok"
    case "add":
        guard case .switched = v5.begin("New topic: "+text, language: lang),
              case .step(.switched) = v6.begin("New topic: "+text, language: lang),
              v5.setEmbeddedProfile(text,description:a[3]), v6.setEmbeddedProfile(text,description:a[3])
        else { fatalError() }
        return "ok"
    case "v5":
        let step = v5.beginEmbedded(text,language:lang)
        let status: String
        if case .dialogue(.ready(let work)) = step {
            status = ready(work,work.turn.reference,0) { v5.finish(work,answer:$0) }
        } else { status = describe(step) }
        return (v5.current ?? "-")+"|"+status
    case "v6", "trace":
        let status: String
        switch v6.begin(text,language:lang) {
        case .ready(let item):
            status = ready(item.work,item.reference,item.depth) { v6.finish(item,answer:$0) } + (a[0] == "trace" && item.resolvedByContext ? "|context" : "")
        case .step(let step): status = describe(step)
        case .needsContext: status = "clarify"
        }
        return (v6.current ?? "-")+"|"+status
    default: fatalError()
    }
}
while let line = readLine() { print(run(line.components(separatedBy:"|"))) }
