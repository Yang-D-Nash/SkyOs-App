import Foundation

/// Transient UI identity, not authorization. Services retain session and server authority.
struct ChatWorkspaceContext: Equatable {
    let id: String
    let accessRevision: Int
    static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.accessRevision == rhs.accessRevision && lhs.id.utf16.elementsEqual(rhs.id.utf16)
    }
}

struct ChatWorkspaceLeaveRequest {
    enum Outcome { case blocked, confirmDiscard, leave }
    let context: ChatWorkspaceContext
    let draft: String
    static func outcome(draft: String, busy: Bool) -> Outcome {
        busy ? .blocked : draft.isEmpty ? .leave : .confirmDiscard
    }
    func canDiscard(context: ChatWorkspaceContext, draft: String, busy: Bool) -> Bool {
        !busy && self.context == context && self.draft.utf16.elementsEqual(draft.utf16)
    }
}

/// A frozen decision is consumed before dispatch and must still describe the current report.
struct ChatModerationDecision {
    let context: ChatWorkspaceContext
    let reportRevision: Int
    let decision: String
    let note: String
    static func prepare(context: ChatWorkspaceContext, revision: Int, status: String, decision: String,
                        note: String, busy: Bool) -> Self? {
        guard !busy, !context.id.isEmpty, revision >= 0, status == "open",
              ["dismiss", "suspend"].contains(decision),
              !note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, note.utf16.count <= 500 else { return nil }
        return .init(context: context, reportRevision: revision, decision: decision, note: note)
    }
    func isCurrent(context: ChatWorkspaceContext, revision: Int, status: String, note: String, busy: Bool) -> Bool {
        !busy && self.context == context && reportRevision == revision && status == "open" && self.note.utf16.elementsEqual(note.utf16)
    }
}

enum SupportRequestActions {
    static func canManage(status: String) -> Bool { ["requested", "assigned", "in_progress"].contains(status) }
}
