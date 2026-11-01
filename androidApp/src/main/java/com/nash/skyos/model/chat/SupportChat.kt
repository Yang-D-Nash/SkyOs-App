package com.nash.skyos.model.chat

data class SupportTicket(val id: String, val title: String, val body: String, val status: String,
    val revision: Long, val createdAt: Long, val liveRequested: Boolean)
data class SupportMessages(val messages: List<ChatMessage>, val cursor: Long?, val status: String, val canSend: Boolean)
interface SupportChatRepository {
    fun observeAccountChanges(onChange: () -> Unit): () -> Unit = { }
    suspend fun list(mode: String): List<SupportTicket>
    suspend fun create(id: String, title: String, body: String, live: Boolean)
    suspend fun change(action: String, item: SupportTicket, target: String?)
    suspend fun messages(id: String, cursor: Long?): SupportMessages
    suspend fun send(id: String, messageId: String, text: String)
}
