package com.nash.skyos.ui.model

/** Local UI target only. The epoch distinguishes repeated logins to the same account. */
internal data class AiConversationActionContext(val epoch: String, val sessionId: String?) {
    fun allows(current: AiConversationActionContext, busy: Boolean): Boolean =
        !busy && epoch.isNotBlank() && !sessionId.isNullOrBlank() && this == current
}

/** In-memory draft only, not durable storage or a synchronization acknowledgement. */
internal data class AiConversationRenameDraft(
    val context: AiConversationActionContext? = null,
    val text: String = "",
    val sourceTitle: String = "",
    val editRevision: Long = 0,
) {
    fun synchronizing(context: AiConversationActionContext, title: String): AiConversationRenameDraft =
        if (this.context != context) AiConversationRenameDraft(context, title, title)
        else if (text == sourceTitle) copy(text = title, sourceTitle = title) else this

    fun editing(text: String): AiConversationRenameDraft = copy(text = text,
        editRevision = if (text == this.text) editRevision else editRevision + 1)

    /** Explicit conflict recovery only, never called by metadata synchronization. */
    fun rebasing(sourceTitle: String, context: AiConversationActionContext): AiConversationRenameDraft =
        if (this.context == context) copy(sourceTitle = sourceTitle) else this

    fun acceptingLocalTitle(title: String, submitted: String, context: AiConversationActionContext,
        submittedRevision: Long? = null): AiConversationRenameDraft =
        if (this.context == context && text == submitted && (submittedRevision == null || submittedRevision == editRevision))
            copy(text = title, sourceTitle = title) else this
}
