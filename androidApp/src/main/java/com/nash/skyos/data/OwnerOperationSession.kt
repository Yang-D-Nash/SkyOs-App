package com.nash.skyos.data

import com.skydown.shared.model.isPlatformOwner
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.ensureActive

/** One captured context across multiple awaits; no SDK IO or authorization grant. */
class OwnerOperationSession(private val currentUID: () -> String?) {
    private val lease = AppSessionStore.currentUser.value?.id?.let(AppSessionStore::captureSession)
    fun validate() {
        if (lease == null || !AppSessionStore.isCurrent(lease) || currentUID() != lease.uid ||
            AppSessionStore.currentUser.value?.isPlatformOwner != true) {
            throw CancellationException("Owner-Sitzung geändert. Serverstand vor Wiederholung prüfen.")
        }
    }
    suspend fun <T> run(action: suspend () -> T): T {
        currentCoroutineContext().ensureActive()
        validate()
        val result = try { action() } catch (error: Exception) { validate(); throw error }
        currentCoroutineContext().ensureActive()
        validate()
        return result
    }
}
