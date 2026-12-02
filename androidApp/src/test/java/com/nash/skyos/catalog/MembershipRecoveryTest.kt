package com.nash.skyos.catalog

import com.nash.skyos.model.MembershipRecoveryAdmission
import com.nash.skyos.model.MembershipRecoveryConfirmation
import com.nash.skyos.model.MembershipRecoveryContext
import com.nash.skyos.model.MembershipRecoveryPhase
import com.nash.skyos.model.MembershipRecoveryReason
import com.nash.skyos.model.MembershipRecoveryReceipt
import com.nash.skyos.model.MembershipRecoveryServing
import com.nash.skyos.model.MembershipRecoveryStore
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.cancelAndJoin
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.NonCancellable
import kotlinx.coroutines.async
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withContext
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertNull
import org.junit.Test

class MembershipRecoveryTest {
    private class Memory : MembershipRecoveryServing {
        var admission: MembershipRecoveryAdmission? = null
        var receipts = emptyList<MembershipRecoveryReceipt>()
        var confirmation = MembershipRecoveryConfirmation("active", "play_store", "creator")
        var reads = 0; var queries = 0; var syncs = 0; var refreshes = 0
        var inspectFails = false; var refreshFails = false; var queryFails = false
        var syncGate: CompletableDeferred<Unit>? = null; var queryGate: CompletableDeferred<Unit>? = null
        var ignoreCancellation = false
        override suspend fun inspect(accountID: String): MembershipRecoveryAdmission? { reads++; check(!inspectFails); return admission }
        override suspend fun owned(): List<MembershipRecoveryReceipt> { queries++; queryGate?.await(); check(!queryFails); return receipts }
        override suspend fun sync(receipts: List<MembershipRecoveryReceipt>, accountID: String): MembershipRecoveryConfirmation {
            syncs++; if (ignoreCancellation) withContext(NonCancellable) { syncGate?.await() } else syncGate?.await(); return confirmation
        }
        override suspend fun refresh(context: MembershipRecoveryContext) { refreshes++; check(!refreshFails) }
    }
    private val owned = MembershipRecoveryReceipt("creator.year", "memory-token", "binding:A", false)
    private val reserved = MembershipRecoveryAdmission("reserved", "play_store", "creator.year")
    private fun store(service: Memory, context: () -> MembershipRecoveryContext? = { MembershipRecoveryContext("A", "1") }, now: () -> Long = { 0 }) =
        MembershipRecoveryStore(service, context, { "binding:$it" }, { setOf("creator.year") }, "play_store", now)

    @Test fun pendingNeverAcknowledgesOrGrantsThenPurchasedIsReconciled() = runBlocking {
        val io = Memory(); io.admission = reserved; io.receipts = listOf(owned.copy(pending = true))
        val recovery = store(io); recovery.resume()
        assertEquals(MembershipRecoveryPhase.Pending, recovery.state.value.phase); assertEquals(0, io.syncs); assertEquals(0, io.refreshes)
        assertNull(recovery.beginPurchase())
        io.receipts = listOf(owned); recovery.resume(MembershipRecoveryReason.Event)
        assertEquals(MembershipRecoveryPhase.Confirmed, recovery.state.value.phase); assertEquals(1, io.syncs); assertEquals(1, io.refreshes)
        assertNull(recovery.beginPurchase())
    }
    @Test fun restartKeepsUnknownJournalOpenAndNeverRelaunchesOrCancels() = runBlocking {
        val io = Memory(); io.admission = reserved
        for (i in 0..1) {
            val recovery = store(io); recovery.resume()
            assertEquals(MembershipRecoveryPhase.Unresolved, recovery.state.value.phase); assertNull(recovery.beginPurchase())
        }
        assertEquals(0, io.syncs)
    }
    @Test fun foreignLegacyUnknownAmbiguousAndContradictoryReceiptsAreReviewOnly() = runBlocking {
        for (rows in listOf(listOf(owned.copy(binding = null)), listOf(owned.copy(binding = "binding:B")),
            listOf(owned.copy(productID = "unknown")), listOf(owned.copy(proof = "")), listOf(owned, owned.copy(proof = "second-token")),
            listOf(owned, owned.copy(pending = true)))) {
            val io = Memory(); io.receipts = rows; val recovery = store(io); recovery.resume()
            assertEquals(MembershipRecoveryPhase.Review, recovery.state.value.phase); assertEquals(0, io.syncs)
        }
    }
    @Test fun exactDuplicatesOnlySyncOnceAndLateRepeatedEventsUseShortCache() = runBlocking {
        val io = Memory(); io.receipts = listOf(owned, owned); var now = 0L
        val recovery = store(io, now = { now }); recovery.resume(); recovery.resume(MembershipRecoveryReason.Event)
        assertEquals(1, io.syncs); now = 31_000; recovery.resume(); assertEquals(2, io.syncs)
        recovery.resume(MembershipRecoveryReason.Manual); assertEquals(3, io.syncs)
    }
    @Test fun eventDuringPendingQueryIsNotLostAndDoesNotMakeTwoConcurrentChecks() = runBlocking {
        val io = Memory(); io.admission = reserved; io.receipts = listOf(owned.copy(pending = true)); io.queryGate = CompletableDeferred()
        val recovery = store(io); val first = async(start = CoroutineStart.UNDISPATCHED) { recovery.resume() }
        recovery.resume(MembershipRecoveryReason.Event); recovery.resume(MembershipRecoveryReason.Event)
        assertEquals(1, io.queries)
        io.receipts = listOf(owned); io.queryGate!!.complete(Unit); first.await()
        assertEquals(MembershipRecoveryPhase.Confirmed, recovery.state.value.phase); assertEquals(1, io.syncs); assertEquals(2, io.queries)
    }
    @Test fun emptyDoesNotMeanCanceledAndFailedInspectionCannotBecomeNone() = runBlocking {
        val io = Memory(); val recovery = store(io); recovery.resume(); assertEquals(MembershipRecoveryPhase.None, recovery.state.value.phase)
        io.inspectFails = true; recovery.resume(MembershipRecoveryReason.Manual); assertEquals(MembershipRecoveryPhase.Retry, recovery.state.value.phase)
        io.receipts = listOf(owned); recovery.resume(MembershipRecoveryReason.Manual); assertEquals(0, io.syncs)
        io.receipts = emptyList()
        assertNull(recovery.beginPurchase()); assertEquals(0, io.syncs)
        io.inspectFails = false; io.admission = reserved.copy(provider = "app_store"); recovery.resume(MembershipRecoveryReason.Manual)
        assertEquals(MembershipRecoveryPhase.Review, recovery.state.value.phase)
    }
    @Test fun unknownServerStatusOrProviderCannotInventActivation() = runBlocking {
        for (result in listOf(MembershipRecoveryConfirmation("pending", "play_store", "creator"), MembershipRecoveryConfirmation("active", "stripe", "creator"),
            MembershipRecoveryConfirmation("active", "play_store", "unknown"), MembershipRecoveryConfirmation("", "play_store", "creator"))) {
            val io = Memory(); io.receipts = listOf(owned); io.confirmation = result; val recovery = store(io); recovery.resume()
            assertNotEquals(MembershipRecoveryPhase.Confirmed, recovery.state.value.phase); assertEquals(0, io.refreshes)
        }
    }
    @Test fun rapidAccountRoundTripCannotPublishOrRefreshOldReplyAndCleanupPreservesNewWork() = runBlocking {
        val io = Memory(); io.receipts = listOf(owned); io.syncGate = CompletableDeferred(); io.ignoreCancellation = true
        var context: MembershipRecoveryContext? = MembershipRecoveryContext("A", "1")
        val recovery = store(io, context = { context })
        val old = async(start = CoroutineStart.UNDISPATCHED) { recovery.resume() }
        context = MembershipRecoveryContext("B", "2"); recovery.invalidate(); context = MembershipRecoveryContext("A", "3")
        io.receipts = emptyList(); io.queryGate = CompletableDeferred()
        val next = async(start = CoroutineStart.UNDISPATCHED) { recovery.resume() }
        io.syncGate!!.complete(Unit); old.await()
        assertEquals(0, io.refreshes); assertEquals(MembershipRecoveryPhase.Checking, recovery.state.value.phase)
        io.queryGate!!.complete(Unit); next.await(); assertEquals(MembershipRecoveryPhase.None, recovery.state.value.phase)
    }
    @Test fun cancelledAndFailedReadsOrProfileRefreshRemainRetryableWithoutClearingJournal() = runBlocking {
        val io = Memory(); io.admission = reserved; io.queryGate = CompletableDeferred(); val recovery = store(io)
        val work = launch(start = CoroutineStart.UNDISPATCHED) { recovery.resume() }; work.cancelAndJoin()
        assertEquals(MembershipRecoveryPhase.Retry, recovery.state.value.phase)
        io.queryGate = null; io.queryFails = true; recovery.resume(MembershipRecoveryReason.Manual); assertEquals(MembershipRecoveryPhase.Retry, recovery.state.value.phase)
        io.queryFails = false; io.receipts = listOf(owned); io.refreshFails = true; recovery.resume(MembershipRecoveryReason.Manual)
        assertEquals(MembershipRecoveryPhase.Retry, recovery.state.value.phase)
        io.refreshFails = false; recovery.resume(MembershipRecoveryReason.Manual); assertEquals(MembershipRecoveryPhase.Confirmed, recovery.state.value.phase)
    }
    @Test fun purchaseLeaseAndForegroundChecksCannotOverlapAndContextChangeInvalidatesAdmission() = runBlocking {
        val io = Memory(); var context: MembershipRecoveryContext? = MembershipRecoveryContext("A", "1")
        val recovery = store(io, context = { context }); recovery.resume(); val ticket = recovery.beginPurchase()!!
        recovery.resume(); assertEquals(1, io.queries); assertNull(recovery.beginPurchase())
        recovery.endPurchase(ticket); recovery.resume(); assertEquals(2, io.queries)
        context = MembershipRecoveryContext("B", "2"); assertNull(recovery.beginPurchase())
    }
    @Test fun directVerifiedPurchaseSeedsOnlyMatchingCurrentLeaseAndAvoidsImmediateDuplicateVerification() = runBlocking {
        val io = Memory(); val recovery = store(io); recovery.resume(); val lease = recovery.beginPurchase()!!
        recovery.recordVerified(lease, listOf("memory-token"), MembershipRecoveryConfirmation("pending", "play_store", "creator"))
        assertEquals(MembershipRecoveryPhase.Checking, recovery.state.value.phase)
        recovery.recordVerified(lease, listOf("memory-token"), MembershipRecoveryConfirmation("active", "play_store", "creator"))
        recovery.endPurchase(lease); io.receipts = listOf(owned); recovery.resume(MembershipRecoveryReason.Event)
        assertEquals(MembershipRecoveryPhase.Confirmed, recovery.state.value.phase); assertEquals(0, io.syncs)
        recovery.invalidate(); recovery.recordVerified(lease, listOf("memory-token"), MembershipRecoveryConfirmation("active", "play_store", "creator"))
        assertEquals(MembershipRecoveryPhase.Idle, recovery.state.value.phase)
    }
}
