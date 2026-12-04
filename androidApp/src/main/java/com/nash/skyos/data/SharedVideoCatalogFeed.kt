package com.nash.skyos.data

import android.os.Handler
import android.os.Looper
import com.nash.skyos.ui.model.VideoHubSnapshot
import java.util.UUID

/**
 * One Firestore listener per catalog scope, shared by every screen that shows the video catalog
 * (Video tab, Music, artist pages). New screens get the last snapshot replayed instead of opening
 * another listener. The public scope stays warm for a short grace period after the last screen
 * leaves, so coming back costs no fresh read; the admin scope stops as soon as nobody observes it.
 * A failed listener is dropped, so the next subscriber (a retry) starts a fresh one.
 */
object SharedVideoCatalogFeed {
    const val PUBLIC_IDLE_GRACE_MILLIS = 10 * 60 * 1000L

    private class Scope {
        var isListening = false
        var stopListening: (() -> Unit)? = null
        var latest: Result<VideoHubSnapshot>? = null
        val subscribers = LinkedHashMap<UUID, (Result<VideoHubSnapshot>) -> Unit>()
        var idleToken: UUID? = null
    }

    private val lock = Any()
    private val scopes = HashMap<Boolean, Scope>()
    private val mainHandler by lazy { Handler(Looper.getMainLooper()) }

    fun subscribe(
        isAdmin: Boolean,
        listen: (emit: (Result<VideoHubSnapshot>) -> Unit) -> () -> Unit,
        deliver: (Result<VideoHubSnapshot>) -> Unit,
    ): () -> Unit {
        val id = UUID.randomUUID()
        val needsListener: Boolean
        val replay: Result<VideoHubSnapshot>?
        synchronized(lock) {
            val scope = scopes.getOrPut(isAdmin) { Scope() }
            scope.subscribers[id] = deliver
            scope.idleToken = null
            needsListener = !scope.isListening
            replay = if (needsListener) null else scope.latest
            if (needsListener) {
                scope.isListening = true
                scope.latest = null
            }
        }

        if (needsListener) {
            val stop = listen { result -> publish(result, isAdmin) }
            val keep = synchronized(lock) {
                val scope = scopes[isAdmin]
                if (scope != null && scope.isListening && scope.stopListening == null) {
                    scope.stopListening = stop
                    true
                } else {
                    false
                }
            }
            if (!keep) stop()
        } else if (replay != null) {
            mainHandler.post { deliver(replay, id, isAdmin) }
        }

        return { unsubscribe(id, isAdmin) }
    }

    private fun publish(result: Result<VideoHubSnapshot>, isAdmin: Boolean) {
        var failedListener: (() -> Unit)? = null
        val deliveries = synchronized(lock) {
            val scope = scopes[isAdmin]?.takeIf { it.isListening } ?: return
            if (result.isSuccess) {
                scope.latest = result
            } else {
                failedListener = scope.stopListening
                scope.isListening = false
                scope.stopListening = null
                scope.latest = null
                if (scope.subscribers.isEmpty()) scopes.remove(isAdmin)
            }
            scope.subscribers.values.toList()
        }
        failedListener?.invoke()
        deliveries.forEach { it(result) }
    }

    private fun deliver(result: Result<VideoHubSnapshot>, id: UUID, isAdmin: Boolean) {
        val delivery = synchronized(lock) { scopes[isAdmin]?.subscribers?.get(id) }
        delivery?.invoke(result)
    }

    private fun unsubscribe(id: UUID, isAdmin: Boolean) {
        var stopNow: (() -> Unit)? = null
        var idleToken: UUID? = null
        synchronized(lock) {
            val scope = scopes[isAdmin] ?: return
            scope.subscribers.remove(id)
            if (scope.subscribers.isNotEmpty()) return
            if (isAdmin || !scope.isListening) {
                scopes.remove(isAdmin)
                stopNow = scope.stopListening
            } else {
                idleToken = UUID.randomUUID().also { scope.idleToken = it }
            }
        }
        stopNow?.invoke()
        idleToken?.let { token ->
            mainHandler.postDelayed({ stopIfIdle(token, isAdmin) }, PUBLIC_IDLE_GRACE_MILLIS)
        }
    }

    private fun stopIfIdle(token: UUID, isAdmin: Boolean) {
        val stop = synchronized(lock) {
            val scope = scopes[isAdmin]
            if (scope == null || scope.idleToken != token || scope.subscribers.isNotEmpty()) return
            scopes.remove(isAdmin)
            scope.stopListening
        }
        stop?.invoke()
    }
}
