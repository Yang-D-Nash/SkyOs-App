package com.nash.skyos.catalog

import com.nash.skyos.model.catalog.CheckoutRecoveryExecution
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.cancelAndJoin
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class CheckoutRecoveryExecutionTest {
    @Test fun cancelledReadReleasesCurrentSession() = runBlocking {
        var busy = false
        val entered = CompletableDeferred<Unit>()
        val job = launch {
            CheckoutRecoveryExecution.run({ true }, { busy = it }) {
                entered.complete(Unit)
                CompletableDeferred<Unit>().await()
            }
        }
        entered.await()
        assertTrue(busy)
        job.cancelAndJoin()
        assertFalse(busy)
    }

    @Test fun oldACompletionCannotUnlockNewASession() = runBlocking {
        var epoch = 1
        var uid = "A"
        var busy = false
        val release = CompletableDeferred<Unit>()
        val entered = CompletableDeferred<Unit>()
        val writes = mutableListOf<Boolean>()
        val job = launch {
            CheckoutRecoveryExecution.run({ uid == "A" && epoch == 1 }, { busy = it; writes += it }) {
                entered.complete(Unit); release.await()
            }
        }
        entered.await()
        uid = "B"; epoch = 2
        uid = "A"; epoch = 3
        busy = true // The new A session has its own status read.
        release.complete(Unit); job.join()
        assertTrue(busy)
        assertEquals(listOf(true), writes)
    }

    @Test fun cancelledOldAReadCannotUnlockNewA() = runBlocking {
        var epoch = 1
        val entered = CompletableDeferred<Unit>()
        val writes = mutableListOf<Boolean>()
        val job = launch {
            CheckoutRecoveryExecution.run({ epoch == 1 }, { writes += it }) {
                entered.complete(Unit); CompletableDeferred<Unit>().await()
            }
        }
        entered.await(); epoch = 3; job.cancelAndJoin()
        assertEquals(listOf(true), writes)
    }

    @Test fun failureReleasesBusyButDoesNotBecomeSuccess() = runBlocking {
        val writes = mutableListOf<Boolean>()
        var failed = false
        try {
            CheckoutRecoveryExecution.run({ true }, { writes += it }) { throw IllegalStateException("unresolved") }
        } catch (_: IllegalStateException) { failed = true }
        assertTrue(failed)
        assertEquals(listOf(true, false), writes)
    }

    @Test fun staleLeaseCannotStartRead() = runBlocking {
        var started = false
        val result = CheckoutRecoveryExecution.run({ false }, { started = true }) { started = true }
        assertNull(result)
        assertFalse(started)
    }
}
