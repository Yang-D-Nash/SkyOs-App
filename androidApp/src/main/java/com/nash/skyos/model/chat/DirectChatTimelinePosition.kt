package com.nash.skyos.model.chat

/** Viewport hint only: never a persisted unread count or a delivery/read receipt. */
data class DirectChatTimelinePosition(val tailId: String? = null, val hasNewMessages: Boolean = false, val shouldScroll: Boolean = false) {
    fun update(messages: List<ChatMessage>, followingLatest: Boolean, sending: Boolean, searching: Boolean): DirectChatTimelinePosition {
        val latest = messages.lastOrNull() ?: return DirectChatTimelinePosition()
        val visible = followingLatest && !searching
        if (latest.id == tailId) return copy(hasNewMessages = if (visible) false else hasNewMessages, shouldScroll = false)
        val scroll = tailId == null || (!searching && (followingLatest || (sending && latest.own)))
        val previousIndex = messages.indexOfFirst { it.id == tailId }
        val incoming = previousIndex >= 0 && messages.drop(previousIndex + 1).any { !it.own }
        return DirectChatTimelinePosition(latest.id, !scroll && (hasNewMessages || incoming), scroll)
    }
}
