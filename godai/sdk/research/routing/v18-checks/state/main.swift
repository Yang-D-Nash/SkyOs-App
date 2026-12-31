import Foundation
typealias V = GodaiEmbeddingV18
let sessions = [V(), V()]
var items: [String:V.Request] = [:]
var prompts: [String:GodaiClarifier.Prompt] = [:]
func describe(_ result: V.Result, _ id: String) -> String {
    switch result {
    case .ready(let item):
        items[id] = item
        switch item.work.turn.decision {
        case .standard(let original):
            let numbers = item.vector?.map {String($0)}.joined(separator:",") ?? "-"
            return "ready|\(item.depth)|\(item.reference?.text ?? "-")|\(original)|\(numbers)"
        case .fact(let a), .rule(let a): return a.text
        default: fatalError()
        }
    case .needsContext: return "clarify"
    case .step(let step):
        switch step {
        case .switched: return "switch"
        case .blocked: return "blocked"
        case .closed: return "closed"
        case .reference: return "graph"
        case .dialogue(let d):
            switch d {
            case .ask(let p): prompts[id] = p; return "ask"
            case .stale: return "stale"
            case .cancelled: return "cancelled"
            case .terminal(.command): return "command"
            case .terminal(.abstain): return "abstain"
            default: fatalError()
            }
        }
    }
}
while let line = readLine() {
    let a = line.components(separatedBy:"|")
    let s = sessions[Int(a[0])!]
    let output: String
    switch a[1] {
    case "reason":
        let lang: GodaiClarifier.Language = a[4] == "de" ? .de:.en
        guard case .needsContext(let reason) = s.begin(a[3], language: lang) else { fatalError() }
        output = reason.rawValue + "|" + reason.prompt(lang)
    case "ask": output = describe(s.begin(a[3], language:a[4] == "de" ? .de:.en), a[2])
    case "reply": output = describe(s.reply(prompts[a[2]]!,answer:a[3]), a[2])
    case "profile": output = String(s.setEmbeddedProfile(a[2], description:a[3]))
    case "finish": output = String(s.finish(items[a[2]]!, answer:a.count>3 ? a[3] : nil))
    case "cancel": output = String(s.cancel(items[a[2]]!))
    case "forget": output = String(s.forget(a[2]))
    case "clear": s.clear(); output = "ok"
    case "close": s.close(); output = "ok"
    default: fatalError()
    }
    print((s.current ?? "-")+"|"+output)
}
