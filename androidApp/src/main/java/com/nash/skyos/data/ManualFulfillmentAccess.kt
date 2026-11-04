package com.nash.skyos.data

import kotlinx.coroutines.CoroutineScope

/** Bound once at editor creation; losing that session cannot make this instance current again. */
interface ManualFulfillmentAccess {
    fun isCurrent(): Boolean
    fun observe(scope: CoroutineScope, onInvalidated: () -> Unit): () -> Unit
}
