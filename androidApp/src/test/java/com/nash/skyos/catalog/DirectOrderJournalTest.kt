package com.nash.skyos.catalog

import com.nash.skyos.model.catalog.DirectOrderIntent
import com.nash.skyos.model.catalog.DirectOrderJournal
import com.nash.skyos.model.catalog.DirectOrderJournalPersistence
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class DirectOrderJournalTest {
    @Test fun receiptCannotAcceptWrongMissingOrReplacedIntentAndNeverDeletes() {
        val disk = Memory()
        val journal = DirectOrderJournal(disk)
        val original = journal.reserve("A", "intent")
        journal.validateReceipt(original, "receipt", "receipt")
        for ((received, expected) in listOf("wrong" to "receipt", "" to "", "receipt" to "")) {
            assertTrue(runCatching { journal.validateReceipt(original, received, expected) }.isFailure)
        }
        assertEquals(original, disk.records["A"])
        disk.records["A"] = original.copy(payload = "changed")
        assertTrue(runCatching { journal.validateReceipt(original, "receipt", "receipt") }.isFailure)
        disk.records.remove("A")
        assertTrue(runCatching { journal.validateReceipt(original, "receipt", "receipt") }.isFailure)
    }
    private class Memory : DirectOrderJournalPersistence {
        val records = mutableMapOf<String, DirectOrderIntent>()
        var fails = false
        override fun load(owner: String) = records[owner]?.copy()
        override fun save(intent: DirectOrderIntent) {
            check(!fails)
            records[intent.owner] = intent.copy()
        }
        override fun remove(owner: String) { check(!fails); records.remove(owner) }
    }
    @Test fun recreatedJournalReusesTimeoutIdentityAndRejectsChangedIntent() {
        val disk = Memory()
        val original = DirectOrderJournal(disk).reserve("A", "intent")
        val restarted = DirectOrderJournal(disk)
        assertEquals(original, restarted.reserve("A", "intent"))
        assertTrue(runCatching { restarted.reserve("A", "changed") }.isFailure)
        assertEquals(original, disk.records["A"])
        assertNotEquals(original.requestID, restarted.reserve("B", "intent").requestID)
    }
    @Test fun failedSaveNeverAcknowledgesAnUnstoredRequest() {
        val disk = Memory().also { it.fails = true }
        assertTrue(runCatching { DirectOrderJournal(disk).reserve("A", "intent") }.isFailure)
        assertTrue(disk.records.isEmpty())
    }
    @Test fun completionFailureAndDeleteFailureRetainJournalThenRetryReleasesOnlyMatchingOwner() {
        val disk = Memory()
        val journal = DirectOrderJournal(disk)
        val original = journal.reserve("A", "intent")
        journal.reserve("B", "other")
        assertTrue(runCatching { journal.release("A", original.requestID) { error("Cart save failed") } }.isFailure)
        assertEquals(original, disk.records["A"])
        var called = false
        assertTrue(runCatching { journal.release("A", java.util.UUID.randomUUID().toString()) { called = true } }.isFailure)
        assertTrue(!called)
        disk.fails = true
        assertTrue(runCatching { journal.release("A", original.requestID) { called = true } }.isFailure)
        assertTrue(called)
        assertEquals(original, disk.records["A"])
        disk.fails = false
        journal.release("A", original.requestID) {}
        assertTrue(disk.records["A"] == null && disk.records["B"] != null)
        assertNotEquals(original.requestID, journal.reserve("A", "intent").requestID)
        disk.remove("B")
        assertTrue(disk.records["A"] != null && disk.records["B"] == null)
    }
}
