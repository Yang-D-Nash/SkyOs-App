package com.nash.skyos.model.chat

import java.util.concurrent.atomic.AtomicLong
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.ensureActive

/** A retained ViewModel may not consume a reply from before its private-state reset. */
class SessionBoundDirectChatRepository(private val source: DirectChatRepository) : DirectChatRepository by source {
    private val epoch = AtomicLong()
    override fun observeAccountChanges(onChange: () -> Unit): () -> Unit = source.observeAccountChanges {
        epoch.incrementAndGet(); onChange()
    }
    private suspend fun validate(captured: Long) {
        currentCoroutineContext().ensureActive()
        if (captured != epoch.get()) throw CancellationException("Chat session changed")
    }
    private suspend fun <T> call(action: suspend () -> T): T {
        val captured = epoch.get()
        try {
            val result = action()
            validate(captured)
            return result
        } catch (error: Exception) {
            validate(captured)
            throw error
        }
    }
    override suspend fun profile() = call { source.profile() }
    override suspend fun setup(handle: String, name: String) = call { source.setup(handle, name) }
    override suspend fun inbox(cursor: String?) = call { source.inbox(cursor) }
    override suspend fun messages(id: String, cursor: String?) = call { source.messages(id, cursor) }
    override suspend fun request(handle: String) = call { source.request(handle) }
    override suspend fun send(id: String, text: String, messageId: String) = call { source.send(id, text, messageId) }
    override suspend fun act(action: String, id: String, reason: String?) = call { source.act(action, id, reason) }
}
