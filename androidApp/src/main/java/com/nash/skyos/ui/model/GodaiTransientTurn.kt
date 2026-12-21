package com.nash.skyos.ui.model

/** A pending/failed display turn is neither history nor a provider idempotency key. */
internal data class GodaiTransientTurn(val prompt: String, val mode: AiComposerMode, val user: AiMessage, val assistant: AiMessage) {
    fun contains(id: String): Boolean = id == user.id || id == assistant.id
}

internal data class GodaiConversationDraft(val text: String, val mode: AiComposerMode)
