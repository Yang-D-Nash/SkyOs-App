package com.nash.skyos.model.chat

import kotlinx.coroutines.flow.Flow

data class ChatProfile(val handle: String, val name: String, val disabled: Boolean = false)
data class ChatSummary(val id: String, val peer: ChatProfile, val status: String, val incoming: Boolean, val updatedAt: Long)
data class ChatMessage(val id: String, val text: String, val own: Boolean, val sentAt: Long)
/** `cached`: same-account device cache, shown at once until the server confirms (Owner 04.12.: „immer instant“). */
data class ChatPage<T>(val items: List<T>, val cursor: String?, val cached: Boolean = false)

interface DirectChatRepository {
    /** Auth lifecycle only; normal navigation must not erase drafts. */
    fun observeAccountChanges(onChange: () -> Unit): () -> Unit = { }
    /** The user's own remembered chat profile on this device; the server answer always wins. */
    fun cachedProfile(): ChatProfile? = null
    fun rememberProfile(profile: ChatProfile?) {}
    suspend fun profile(): ChatProfile?
    suspend fun setup(handle: String, name: String)
    suspend fun inbox(cursor: String? = null): ChatPage<ChatSummary>
    suspend fun messages(id: String, cursor: String? = null): ChatPage<ChatMessage>
    suspend fun request(handle: String)
    suspend fun send(id: String, text: String, messageId: String): String
    suspend fun act(action: String, id: String, reason: String? = null)
    fun liveInbox(): Flow<Result<ChatPage<ChatSummary>>>
    fun liveMessages(id: String): Flow<Result<ChatPage<ChatMessage>>>
}
