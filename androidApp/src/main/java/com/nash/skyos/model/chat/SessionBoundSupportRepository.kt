package com.nash.skyos.model.chat

import java.util.concurrent.atomic.AtomicLong
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.ensureActive

class SessionBoundSupportRepository(private val source: SupportChatRepository) : SupportChatRepository by source {
    private val epoch = AtomicLong()
    override fun observeAccountChanges(onChange: () -> Unit): () -> Unit = source.observeAccountChanges {
        epoch.incrementAndGet(); onChange()
    }
    private suspend fun validate(captured: Long) {
        currentCoroutineContext().ensureActive()
        if (captured != epoch.get()) throw CancellationException("Support session changed")
    }
    private suspend fun <T> call(action: suspend () -> T): T {
        val captured = epoch.get()
        try { val result = action(); validate(captured); return result }
        catch (error: Exception) { validate(captured); throw error }
    }
    override suspend fun list(mode: String) = call { source.list(mode) }
    override suspend fun create(id: String, title: String, body: String, live: Boolean) = call { source.create(id, title, body, live) }
    override suspend fun change(action: String, item: SupportTicket, target: String?) = call { source.change(action, item, target) }
    override suspend fun messages(id: String, cursor: Long?) = call { source.messages(id, cursor) }
    override suspend fun send(id: String, messageId: String, text: String) = call { source.send(id, messageId, text) }
}
