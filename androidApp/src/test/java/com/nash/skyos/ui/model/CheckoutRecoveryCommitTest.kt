package com.nash.skyos.ui.model

import com.nash.skyos.model.catalog.CheckoutRecoveryCommit
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/** Actual ordering policy; all ports are memory closures, never preferences, accounts or payments. */
class CheckoutRecoveryCommitTest {
    @Test fun successfulRecoveryPersistsThenFinishesThenPublishes() {
        val events = mutableListOf<String>()
        CheckoutRecoveryCommit.run({ events += "current"; true }, { events += "persist" },
            { events += "finish" }, { events += "publish" })
        assertEquals(listOf("current", "persist", "current", "finish", "current", "publish"), events)
    }

    @Test fun failedCartWriteKeepsPendingAndVisibleCartUntouchedUntilRetry() {
        var persisted = 1
        var visible = 1
        var pending = true
        var fail = true
        val events = mutableListOf<String>()
        fun attempt() = runCatching {
            CheckoutRecoveryCommit.run({ true }, {
                events += "persist"
                if (fail) error("memory write failed")
                persisted = 2
            }, { events += "finish"; pending = false }, { events += "publish"; visible = 2 })
        }
        assertTrue(attempt().isFailure)
        assertEquals(1, persisted); assertEquals(1, visible); assertTrue(pending)
        assertEquals(listOf("persist"), events)
        fail = false
        assertTrue(attempt().isSuccess)
        assertEquals(2, persisted); assertEquals(2, visible); assertFalse(pending)
        assertEquals(listOf("persist", "persist", "finish", "publish"), events)
    }

    @Test fun pendingDeletionFailureNeverPublishesAndRetryUsesTheSameRestoredCart() {
        var persisted = 1
        var visible = 1
        var pending = true
        var fail = true
        var publishCount = 0
        val restoredSnapshot = 2
        fun attempt() = runCatching {
            CheckoutRecoveryCommit.run({ true }, { persisted = restoredSnapshot }, {
                if (fail) error("pending delete failed")
                pending = false
            }, { visible = restoredSnapshot; publishCount += 1 })
        }
        assertTrue(attempt().isFailure)
        assertEquals(2, persisted); assertEquals(1, visible); assertTrue(pending)
        fail = false
        assertTrue(attempt().isSuccess)
        assertEquals(2, persisted); assertEquals(2, visible); assertFalse(pending)
        assertEquals(1, publishCount)
    }

    @Test fun changingContextBeforeOrDuringEitherWritePreventsAnyLaterStage() {
        for (changeAt in listOf("initial", "persist", "finish")) {
            var generation = 1
            val expected = generation
            val events = mutableListOf<String>()
            if (changeAt == "initial") generation += 1
            val result = runCatching {
                CheckoutRecoveryCommit.run({ generation == expected }, {
                    events += "persist"
                    if (changeAt == "persist") generation += 1
                }, {
                    events += "finish"
                    if (changeAt == "finish") generation += 1
                }, { events += "publish" })
            }
            assertTrue(changeAt, result.isFailure)
            val expectedEvents = when (changeAt) {
                "initial" -> emptyList()
                "persist" -> listOf("persist")
                else -> listOf("persist", "finish")
            }
            assertEquals(changeAt, expectedEvents, events)
        }
    }

    @Test fun returningToSameUidDoesNotRestoreAnOldGeneration() {
        var uid = "A"
        var generation = 1
        val expected = generation
        val events = mutableListOf<String>()
        val result = runCatching {
            CheckoutRecoveryCommit.run({ uid == "A" && generation == expected }, {
                events += "persist"
                uid = "B"; generation += 1
                uid = "A"; generation += 1
            }, { events += "finish" }, { events += "publish" })
        }
        assertEquals("A", uid)
        assertTrue(result.isFailure)
        assertEquals(listOf("persist"), events)
    }

    @Test fun exactlyOnceIsACallerPendingGuardNotAClaimOfTheOrderingHelper() {
        var pending = true
        var persistCount = 0
        var publishCount = 0
        fun recoverIfPending() {
            if (!pending) return
            CheckoutRecoveryCommit.run({ true }, { persistCount += 1 },
                { pending = false }, { publishCount += 1 })
        }
        recoverIfPending(); recoverIfPending()
        assertEquals(1, persistCount)
        assertEquals(1, publishCount)
        assertFalse(pending)
    }
}
