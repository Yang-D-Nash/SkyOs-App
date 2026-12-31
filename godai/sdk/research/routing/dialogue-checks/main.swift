import Foundation
typealias D = GodaiDialogue
let sessions = [D(), D()]
var prompts: [String:GodaiClarifier.Prompt] = [:]
var jobs: [String:D.Work] = [:]
func describe(_ step: D.Step, _ key: String) -> String {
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
while let line = readLine() {
    let a = line.components(separatedBy:"|")
    let s = sessions[Int(a[0])!]
    let result: String
    switch a[1] {
    case "begin": result = describe(s.begin(a[3], language:a[2] == "de" ? .de : .en), a[4])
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
    case "clear": s.clear(); result = "ok"
    case "close": s.close(); result = "ok"
    default: fatalError()
    }
    print(s.phase.rawValue + "|" + result)
}
