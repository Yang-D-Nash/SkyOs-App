import Foundation
typealias D = GodaiDialogue
let sessions = [GodaiTopics(), GodaiTopics()]
var prompts: [String:GodaiClarifier.Prompt] = [:]
var jobs: [String:D.Work] = [:]
func dialogue(_ step: D.Step, _ key: String) -> String {
    switch step {
    case .ask(let p):
        prompts[key] = p
        return p.retry ? "retry" : "ask"
    case .ready(let w):
        jobs[key] = w
        switch w.turn.decision {
        case .fact(let a): return "fact|" + a.text
        case .rule(let a): return "rule|" + a.text
        case .standard(let text):
            if let ref = w.turn.reference { return "ref|" + ref.text + "|" + ref.source }
            return w.intents.map { $0.rawValue }.joined(separator:",") + "|" + text
        default: fatalError()
        }
    case .terminal(let d):
        if case .command = d { return "command" }
        if case .abstain = d { return "abstain" }
        fatalError()
    case .stale: return "stale"
    case .closed: return "closed"
    case .cancelled: return "cancelled"
    }
}
var proposals: [String:GodaiEntityGraph.Proposal] = [:]
var choices: [String:GodaiCoreference.Choice] = [:]
func describe(_ step: GodaiTopics.Step, _ key: String) -> String {
    switch step {
    case .switched(let name): return "switch|" + name
    case .blocked(let problem): return problem.rawValue
    case .closed: return "closed"
    case .dialogue(let result): return dialogue(result,key)
    case .reference(let result):
        switch result {
        case .ask(let c): choices[key] = c; return c.names.joined(separator:",")
        case .stale: return "stale"
        case .graph(.missing): return "missing"
        case .graph(.ambiguous): return "ambiguous"
        case .graph(.answer(let value, let path)): return value + "|" + path
        default: fatalError()
        }
    }
}
while let line = readLine() {
    let a = line.components(separatedBy:"|")
    let s = sessions[Int(a[0])!]
    let result: String
    switch a[1] {
    case "begin": result = describe(s.begin(a[3], language:a[2] == "de" ? .de : .en), a[4])
    case "profile":
        let groups = a[3].isEmpty ? [] : a[3].components(separatedBy:";").map { $0.components(separatedBy:",") }
        let vector = a[5].split(separator:",").map { Double($0)! }
        result = String(s.setProfile(a[2], concepts:groups, space:a[4], vector:vector))
    case "semantic":
        let vector = a[5].split(separator:",").map { Double($0)! }
        result = describe(s.beginSemantic(a[3], language:.de, space:a[2], vector:vector),a[4])
    case "auto": result = describe(s.beginAutomatic(a[3], language:a[2] == "de" ? .de : .en), a[4])
    case "reply": result = describe(s.reply(prompts[a[2]]!, answer:a[3]), a[4])
    case "finish": result = String(s.finish(jobs[a[2]]!, answer:a.count > 3 ? a[3] : nil))
    case "cancel": result = String(s.cancel(jobs[a[2]]!))
    case "race":
        let work = jobs[a[2]]!
        let queue = DispatchQueue(label: "test.results")
        final class Counter: @unchecked Sendable {
            var value = 0
        }
        let count = Counter()
        DispatchQueue.concurrentPerform(iterations: 32) { _ in
            if s.finish(work, answer: "once") { queue.sync { count.value += 1 } }
        }
        result = String(count.value)
    case "forget": result = String(s.forget(a[2]))
    case "list": result = s.names.joined(separator:",")
    case "suggest":
        proposals[a[2]] = s.suggest(a[3])
        result = String(proposals[a[2]] != nil)
    case "confirm": result = String(s.confirm(proposals[a[2]]!))
    case "select": result = String(s.selectEntities(a[2].components(separatedBy:",")))
    case "choose": result = describe(s.choose(choices[a[2]]!, name:a[3]), a[2])
    case "clear": s.clear(); result = "ok"
    case "close": s.close(); result = "ok"
    default: fatalError()
    }
    print((s.current ?? "-") + "|" + result)
}
