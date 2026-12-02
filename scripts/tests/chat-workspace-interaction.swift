import Foundation

@main struct ChatWorkspaceChecks {
    static func main() {
        var count = 0
        func check(_ result: Bool) { precondition(result); count += 1 }
        let origin = ChatWorkspaceContext(id: "report", accessRevision: 0)
        let contexts = [origin, ChatWorkspaceContext(id: "other", accessRevision: 0), .init(id: "report", accessRevision: 1), .init(id: "report", accessRevision: 2)]
        for note in ["", " ", "checked", String(repeating: "a", count: 500), String(repeating: "a", count: 501), String(repeating: "😀", count: 250), String(repeating: "😀", count: 251)] {
            for busy in [false, true] {
                let expected: ChatWorkspaceLeaveRequest.Outcome = busy ? .blocked : note.isEmpty ? .leave : .confirmDiscard
                check(ChatWorkspaceLeaveRequest.outcome(draft: note, busy: busy) == expected)
                let request = ChatWorkspaceLeaveRequest(context: origin, draft: note)
                for current in contexts {
                    check(request.canDiscard(context: current, draft: note, busy: busy) == (!busy && current == origin))
                    check(!request.canDiscard(context: current, draft: note + "new", busy: busy))
                }
                for status in ["open", "resolved", "unknown"] {
                    for decision in ["dismiss", "suspend", "other"] {
                        let prepared = ChatModerationDecision.prepare(context: origin, revision: 3, status: status, decision: decision, note: note, busy: busy)
                        let valid = !busy && status == "open" && decision != "other" && !note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && note.utf16.count <= 500
                        check((prepared != nil) == valid)
                        if let prepared {
                            check(prepared.isCurrent(context: origin, revision: 3, status: "open", note: note, busy: false))
                            check(!prepared.isCurrent(context: origin, revision: 4, status: "open", note: note, busy: false))
                            check(!prepared.isCurrent(context: origin, revision: 3, status: "resolved", note: note, busy: false))
                            check(!prepared.isCurrent(context: origin, revision: 3, status: "open", note: note + "new", busy: false))
                            check(!prepared.isCurrent(context: contexts[3], revision: 3, status: "open", note: note, busy: false))
                        }
                    }
                }
            }
        }
        for status in ["requested", "assigned", "in_progress", "closed", "", "future"] {
            check(SupportRequestActions.canManage(status: status) == ["requested", "assigned", "in_progress"].contains(status))
        }
        check(ChatModerationDecision.prepare(context: .init(id: "", accessRevision: 0), revision: 0, status: "open", decision: "dismiss", note: "x", busy: false) == nil)
        check(ChatModerationDecision.prepare(context: origin, revision: -1, status: "open", decision: "dismiss", note: "x", busy: false) == nil)
        let unicodeDraft = ChatWorkspaceLeaveRequest(context: origin, draft: "é")
        check(!unicodeDraft.canDiscard(context: origin, draft: "e\u{301}", busy: false))
        let unicodeDecision = ChatModerationDecision.prepare(context: origin, revision: 3, status: "open", decision: "dismiss", note: "é", busy: false)!
        check(!unicodeDecision.isCurrent(context: origin, revision: 3, status: "open", note: "e\u{301}", busy: false))
        check(ChatWorkspaceContext(id: "é", accessRevision: 0) != ChatWorkspaceContext(id: "e\u{301}", accessRevision: 0))
        print("Chat workspace policy: \(count) assertions passed, simulated drafts/contexts only.")
    }
}
