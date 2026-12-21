package com.nash.skyos.model.chat

import java.util.UUID

/** Unconfirmed delivery identity; not a new message when re-used. The owner checks the account epoch. */
internal data class DirectChatSendAttempt(val text: String, val id: String = UUID.randomUUID().toString()) {
    fun isConfirmed(messages: List<ChatMessage>) = messages.any { it.own && it.id.endsWith("_" + id) }

    fun projection(chatId: String, confirmedId: String, selectedId: String?, messages: List<ChatMessage>,
        chats: List<ChatSummary>, now: Long): Pair<List<ChatMessage>, List<ChatSummary>> =
        (if (selectedId == chatId && messages.none { it.id == confirmedId })
            messages + ChatMessage(confirmedId, text, true, now) else messages) to
            chats.map { if (it.id == chatId) it.copy(updatedAt = now) else it }.sortedByDescending { it.updatedAt }

    companion object {
        fun canSend(text: String): Boolean =
            text.isNotBlank() && text.length <= 2_000 && text.none { it.code < 32 && it !in "\t\n\r" }
    }
}
