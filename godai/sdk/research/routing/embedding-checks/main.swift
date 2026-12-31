import Foundation
let sessions = [GodaiTopics(), GodaiTopics()]
var work: GodaiDialogue.Work?
while let line = readLine() {
    let a = line.components(separatedBy: "|")
    let s = sessions[Int(a[0])!]
    let result: String
    switch a[1] {
    case "encode":
        result = GodaiLocalEmbedding.encode(a[2])?.map { String($0) }.joined(separator: ",") ?? "none"
    case "profile": result = String(s.setEmbeddedProfile(a[2], description: a[3]))
    case "finish": result = String(s.finish(work!, answer: a[2]))
    case "forget": result = String(s.forget(a[2]))
    case "clear": s.clear(); result = "ok"
    case "close": s.close(); result = "ok"
    case "ask":
        switch s.beginEmbedded(a[2], language: .de) {
        case .switched: result = "switch"
        case .closed: result = "closed"
        case .blocked(let p): result = p.rawValue
        case .dialogue(.ready(let item)):
            work = item
            switch item.turn.decision {
            case .standard(let original):
                precondition(original.utf8.elementsEqual(a[2].utf8))
                result = item.turn.reference?.text ?? "standard"
            case .rule(let v), .fact(let v): result = v.text
            default: fatalError()
            }
        case .dialogue(.terminal(.command)): result = "command"
        case .dialogue(.terminal(.abstain)): result = "abstain"
        default: fatalError()
        }
    default: fatalError()
    }
    print((s.current ?? "-") + "|" + result)
}
