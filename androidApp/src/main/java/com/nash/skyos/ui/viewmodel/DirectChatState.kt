package com.nash.skyos.ui.viewmodel

import com.nash.skyos.model.chat.ChatMessage
import com.nash.skyos.model.chat.ChatProfile
import com.nash.skyos.model.chat.ChatSummary

data class DirectChatState(
    val sessionRevision: Long = 0,
    val profile: ChatProfile? = null, val ready: Boolean = false, val busy: Boolean = false,
    val inboxLoaded: Boolean = false, val inboxLoading: Boolean = false,
    val sending: Boolean = false, val error: String? = null, val live: Boolean = false,
    val liveError: String? = null, val chats: List<ChatSummary> = emptyList(),
    val messages: List<ChatMessage> = emptyList(), val selected: ChatSummary? = null,
    val inboxCursor: String? = null, val messageCursor: String? = null,
    val drafts: Map<String, String> = emptyMap(),
    val unconfirmedTexts: Map<String, String> = emptyMap(),
    val sendingChatId: String? = null,
)
