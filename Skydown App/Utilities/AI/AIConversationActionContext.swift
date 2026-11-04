import Foundation

/// Local UI target only. An epoch must distinguish repeated logins to the same account.
struct AIConversationActionContext: Equatable {
    let epoch: String
    let sessionID: String?

    func allows(current: Self, busy: Bool) -> Bool {
        !busy && !epoch.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
            sessionID?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false && self == current
    }
}

/// In-memory editor draft, not durable storage or a synchronization acknowledgement.
struct AIConversationRenameDraft: Equatable {
    let context: AIConversationActionContext?
    let text: String
    let sourceTitle: String
    let editRevision: UInt64

    init(context: AIConversationActionContext? = nil, text: String = "", sourceTitle: String = "", editRevision: UInt64 = 0) {
        self.context = context; self.text = text; self.sourceTitle = sourceTitle; self.editRevision = editRevision
    }

    func synchronizing(context: AIConversationActionContext, title: String) -> Self {
        guard self.context == context else { return .init(context: context, text: title, sourceTitle: title) }
        // A pending/cache echo must not turn an edited draft into a clean baseline.
        guard text == sourceTitle else { return self }
        return .init(context: context, text: title, sourceTitle: title, editRevision: editRevision)
    }

    func editing(_ text: String) -> Self {
        .init(context: context, text: text, sourceTitle: sourceTitle,
              editRevision: text == self.text ? editRevision : editRevision &+ 1)
    }

    /// Explicit conflict recovery only; receiving a snapshot must never invoke this.
    func rebasing(sourceTitle: String, context: AIConversationActionContext) -> Self {
        guard self.context == context else { return self }
        return .init(context: context, text: text, sourceTitle: sourceTitle, editRevision: editRevision)
    }

    func acceptingLocalTitle(_ title: String, submitted: String, context: AIConversationActionContext,
                             submittedRevision: UInt64? = nil) -> Self {
        guard self.context == context, text == submitted,
              submittedRevision == nil || submittedRevision == editRevision else { return self }
        return .init(context: context, text: title, sourceTitle: title, editRevision: editRevision)
    }
}
