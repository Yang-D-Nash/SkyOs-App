package com.nash.skyos.model.chat

import java.util.concurrent.atomic.AtomicLong
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.ensureActive

class SessionBoundChatAdministrationRepository(private val source: ChatAdministrationRepository) : ChatAdministrationRepository by source {
    private val epoch = AtomicLong()
    override fun observeAccessChanges(onChange: () -> Unit): () -> Unit = source.observeAccessChanges {
        epoch.incrementAndGet(); onChange()
    }
    private suspend fun validate(captured: Long) {
        currentCoroutineContext().ensureActive()
        if (epoch.get() != captured) throw CancellationException("Owner access changed")
    }
    private suspend fun <T> call(action: suspend () -> T): T {
        val captured = epoch.get()
        try { val result = action(); validate(captured); return result }
        catch (error: Exception) { validate(captured); throw error }
    }
    override suspend fun reports(cursor: String?) = call { source.reports(cursor) }
    override suspend fun detail(id: String) = call { source.detail(id) }
    override suspend fun resolve(report: ChatReport, decision: String, note: String) = call { source.resolve(report, decision, note) }
    override suspend fun operations(action: String, revision: Long?, policy: Map<String, Long>?, note: String?) =
        call { source.operations(action, revision, policy, note) }
}
