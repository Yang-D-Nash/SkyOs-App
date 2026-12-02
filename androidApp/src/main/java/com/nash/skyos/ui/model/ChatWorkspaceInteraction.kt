package com.nash.skyos.ui.model

/** Transient UI identity, not authorization. Services retain session and server authority. */
data class ChatWorkspaceContext(val id: String, val accessRevision: Long)

data class ChatWorkspaceLeaveRequest(val context: ChatWorkspaceContext, val draft: String) {
    enum class Outcome { Blocked, ConfirmDiscard, Leave }
    companion object {
        fun outcome(draft: String, busy: Boolean): Outcome = if (busy) Outcome.Blocked else if (draft.isEmpty()) Outcome.Leave else Outcome.ConfirmDiscard
    }
    fun canDiscard(context: ChatWorkspaceContext, draft: String, busy: Boolean): Boolean = !busy && this.context == context && this.draft == draft
}

/** A frozen decision is consumed before dispatch and must still describe the current report. */
data class ChatModerationDecision(val context: ChatWorkspaceContext, val reportRevision: Long, val decision: String, val note: String) {
    companion object {
        fun prepare(context: ChatWorkspaceContext, revision: Long, status: String, decision: String, note: String, busy: Boolean): ChatModerationDecision? {
            if (busy || context.id.isEmpty() || revision < 0 || status != "open" || decision !in listOf("dismiss", "suspend") || note.isBlank() || note.length > 500) return null
            return ChatModerationDecision(context, revision, decision, note)
        }
    }
    fun isCurrent(context: ChatWorkspaceContext, revision: Long, status: String, note: String, busy: Boolean): Boolean =
        !busy && this.context == context && reportRevision == revision && status == "open" && this.note == note
}

object SupportRequestActions {
    fun canManage(status: String): Boolean = status in listOf("requested", "assigned", "in_progress")
}
