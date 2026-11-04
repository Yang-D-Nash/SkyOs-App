package com.nash.skyos.model.ai

/** Header protection only. It does not confirm writes, change entries or mutate timestamps. */
class AiConversationTitleOverlay {
    private var receipt: AiConversationTitleReceipt? = null
    private var pending: Pair<AiConversationTitleTarget, String>? = null

    fun reset() { receipt = null; pending = null }
    fun begin(target: AiConversationTitleTarget, visibleTitle: String) { pending = target to visibleTitle }
    fun finish(receipt: AiConversationTitleReceipt?) {
        pending = null
        if (receipt != null) this.receipt = receipt
    }

    fun title(target: AiConversationTitleTarget, sessionId: String, source: String, incoming: String,
        updatedAtEpochMillis: Long, authoritative: Boolean): String {
        if (!AiConversationTitleValidation.sameSession(target.sessionId, sessionId) || target.source != source) return incoming
        pending?.takeIf { it.first == target }?.let { return it.second }
        val confirmed = receipt?.takeIf { it.target == target } ?: return incoming
        return if (!authoritative || updatedAtEpochMillis < confirmed.updatedAtEpochMillis ||
            (updatedAtEpochMillis == confirmed.updatedAtEpochMillis && incoming != confirmed.title)) confirmed.title else incoming
    }
}
