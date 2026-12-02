package com.nash.skyos.ui.model

import com.nash.skyos.data.OwnerNetReviewGateway
import com.nash.skyos.ui.viewmodel.OwnerNetReviewStore
import java.io.File
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.launch
import kotlinx.coroutines.test.runTest
import kotlinx.serialization.Serializable
import kotlinx.serialization.encodeToString
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.boolean
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

@Serializable private data class OwnerNetFixture(val review: OwnerNetReview, val list: OwnerNetReportList)
private class OwnerNetMemory(private val f: OwnerNetFixture) : OwnerNetReviewServing {
    var reads = 0; var inspections = 0; var approvals = 0; var fails = false; var wrongReply = false
    var listGate: CompletableDeferred<Unit>? = null; var approveGate: CompletableDeferred<Unit>? = null
    var last: OwnerNetApproval? = null
    override suspend fun reports(): OwnerNetReportList { reads++; listGate?.await(); check(!fails); return f.list }
    override suspend fun inspect(reportKey: String): OwnerNetReview { inspections++; check(!fails); return f.review }
    override suspend fun approve(approval: OwnerNetApproval): OwnerNetApprovalResult {
        approvals++; last = approval; approveGate?.await(); check(!fails)
        return OwnerNetApprovalResult(1, "approved_for_pooled_financing", approval.reportKey, if (wrongReply) "foreign" else approval.requestId, false)
    }
}
class OwnerNetReviewTest {
    private val codec = Json { encodeDefaults = true }
    private fun fixture(): OwnerNetFixture = Json.decodeFromString(sequenceOf(File("scripts/tests/fixtures/owner-net-review.json"),
        File("../scripts/tests/fixtures/owner-net-review.json")).first(File::exists).readText())
    @Test fun realServerProjectionAndInvalidAmountsShareNativeContract() {
        val f = fixture(); assertTrue(f.review.valid); assertEquals(5880000L, f.review.remainingEurMicros)
        assertFalse(f.review.copy(remainingEurMicros = 0).valid)
        assertFalse(f.review.copy(products = f.review.products + f.review.products).valid)
        assertFalse(f.review.copy(reportNetEurMicros = 9_007_199_254_740_992L).valid)
    }
    @Test fun disabledGatewayNeverInvokesTransport() = runTest {
        var calls = 0; val io = OwnerNetReviewGateway(transport = { calls++; "{}" })
        assertEquals("unavailable", io.reports().status)
        assertTrue(runCatching { io.inspect(fixture().review.reportKey) }.isFailure); assertEquals(0, calls)
    }
    @Test fun confirmationDoubleTapUnknownOutcomeExpiryAndWrongResponse() = runTest {
        val f = fixture(); var now = f.review.reviewedAtMillis
        val context = OwnerNetReviewContext("A", 1); val io = OwnerNetMemory(f)
        val store = OwnerNetReviewStore(io, { context }, { now }); store.bind(context); store.load()
        assertEquals(OwnerNetReviewPhase.List, store.state.value.phase)
        store.inspect("other"); assertEquals(0, io.inspections)
        store.inspect(f.review.reportKey); assertFalse(store.canApprove)
        store.acknowledge(true, false); assertFalse(store.canApprove); store.acknowledge(true, true); assertTrue(store.canApprove)
        val gate = CompletableDeferred<Unit>(); io.approveGate = gate
        val saving = launch(start = CoroutineStart.UNDISPATCHED) { store.approve() }
        store.approve(); assertEquals(1, io.approvals); assertEquals(OwnerNetReviewPhase.Submitting, store.state.value.phase)
        gate.complete(Unit); saving.join(); assertEquals(OwnerNetReviewPhase.Confirmed, store.state.value.phase); assertFalse(store.canApprove)
        val payload = codec.parseToJsonElement(codec.encodeToString(io.last!!)).jsonObject
        assertEquals("approve", payload.getValue("action").jsonPrimitive.content); assertFalse(payload.containsKey("actorUid")); assertFalse(payload.containsKey("netEurMicros"))
        assertEquals(f.review.policyHash, io.last!!.policyHash)
        store.inspect(f.review.reportKey); store.acknowledge(true, true); io.fails = true; io.approveGate = null; store.approve()
        assertEquals(OwnerNetReviewPhase.NeedsCheck, store.state.value.phase); store.approve(); assertEquals(2, io.approvals)
        io.fails = false; store.inspect(f.review.reportKey); store.acknowledge(true, true); now += 300000; store.approve()
        assertEquals(OwnerNetReviewPhase.Expired, store.state.value.phase); assertEquals(2, io.approvals)
        now = f.review.reviewedAtMillis; store.inspect(f.review.reportKey); store.acknowledge(true, true); io.wrongReply = true; store.approve()
        assertEquals(OwnerNetReviewPhase.NeedsCheck, store.state.value.phase)
    }
    @Test fun fastAccountABAAndCancellationDiscardOldPrivateResults() = runTest {
        val f = fixture(); var current: OwnerNetReviewContext? = OwnerNetReviewContext("A", 1)
        val io = OwnerNetMemory(f); val store = OwnerNetReviewStore(io, { current }, { f.review.reviewedAtMillis }); store.bind(current)
        val gate = CompletableDeferred<Unit>(); io.listGate = gate
        val load = launch(start = CoroutineStart.UNDISPATCHED) { store.load() }
        current = OwnerNetReviewContext("B", 2); store.bind(current); current = OwnerNetReviewContext("A", 3); store.bind(current)
        gate.complete(Unit); load.join(); assertTrue(store.state.value.reports.isEmpty()); assertEquals(OwnerNetReviewPhase.Idle, store.state.value.phase)
        io.listGate = CompletableDeferred(); val cancel = launch(start = CoroutineStart.UNDISPATCHED) { store.load() }; cancel.cancel(); cancel.join()
        assertEquals(OwnerNetReviewPhase.Failed, store.state.value.phase); assertFalse(store.state.value.busy)
    }
    @Test fun lostOwnerDuringApprovalNeverReceivesOldSuccessOrPrivateData() = runTest {
        val f = fixture(); var current: OwnerNetReviewContext? = OwnerNetReviewContext("A", 1)
        val io = OwnerNetMemory(f); val store = OwnerNetReviewStore(io, { current }, { f.review.reviewedAtMillis })
        store.bind(current); store.load(); store.inspect(f.review.reportKey); store.acknowledge(true, true)
        val gate = CompletableDeferred<Unit>(); io.approveGate = gate
        val saving = launch(start = CoroutineStart.UNDISPATCHED) { store.approve() }
        current = null; store.bind(null); gate.complete(Unit); saving.join()
        assertNull(store.state.value.review); assertEquals(OwnerNetReviewPhase.Idle, store.state.value.phase)
    }
    @Test fun preparedGatewaySerializesExactReviewedSnapshotAndCorrelatesNoCustomerCredit() = runTest {
        val f = fixture(); var calls = 0
        val gateway = OwnerNetReviewGateway(enabled = true, transport = { raw ->
            calls++; val payload = codec.parseToJsonElement(raw).jsonObject
            when (payload.getValue("action").jsonPrimitive.content) {
                "list" -> codec.encodeToString(f.list)
                "inspect" -> { assertEquals(f.review.reportKey, payload.getValue("reportKey").jsonPrimitive.content); codec.encodeToString(f.review) }
                else -> {
                    assertEquals(f.review.policyHash, payload.getValue("policyHash").jsonPrimitive.content)
                    assertTrue(payload.getValue("acknowledgeNotBankPayout").jsonPrimitive.boolean)
                    assertFalse(payload.containsKey("actorUid"))
                    codec.encodeToString(OwnerNetApprovalResult(1, "approved_for_pooled_financing", f.review.reportKey,
                        payload.getValue("requestId").jsonPrimitive.content, false))
                }
            }
        })
        val c = OwnerNetReviewContext("A", 1); val store = OwnerNetReviewStore(gateway, { c }, { f.review.reviewedAtMillis })
        store.bind(c); store.load(); store.inspect(f.review.reportKey); store.acknowledge(true, true); store.approve()
        assertEquals(3, calls); assertEquals(OwnerNetReviewPhase.Confirmed, store.state.value.phase)
    }
}
