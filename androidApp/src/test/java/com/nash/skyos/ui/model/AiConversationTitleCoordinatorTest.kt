package com.nash.skyos.ui.model

import com.nash.skyos.model.ai.AiConversationTitleCoordinator
import com.nash.skyos.model.ai.AiConversationTitleException
import com.nash.skyos.model.ai.AiConversationTitleFailure
import com.nash.skyos.model.ai.AiConversationTitlePhase
import com.nash.skyos.model.ai.AiConversationTitleReceipt
import com.nash.skyos.model.ai.AiConversationTitleRequest
import com.nash.skyos.model.ai.AiConversationTitleTarget
import com.nash.skyos.model.ai.AiConversationTitleWriting
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.launch
import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/** Memory writer only. No Firebase snapshots, accounts, listeners or server calls. */
class AiConversationTitleCoordinatorTest {
    private val target = AiConversationTitleTarget("A", "bot", "cba4b5c1-8c56-43ef-a82c-a636cdbd2956", 1, 1)
    private val request = AiConversationTitleRequest(target, "Old", "New")
    @Test fun acknowledgedCommitWithoutVerifiedReceiptNeverBecomesConfirmed() = runTest {
        val writer = AiConversationTitleWriting { throw AiConversationTitleException(AiConversationTitleFailure.VerificationUnavailable, commitAcknowledged = true) }
        val coordinator = AiConversationTitleCoordinator(writer) { target }
        assertNull(coordinator.rename(request, online = true, visibleTitle = "Old"))
        assertEquals(AiConversationTitlePhase.Failed, coordinator.state.value.phase)
        assertTrue(coordinator.state.value.commitAcknowledged); assertNull(coordinator.state.value.receipt)
        assertEquals(AiConversationTitleFailure.VerificationUnavailable, coordinator.state.value.failure)
    }
    @Test fun duplicatePendingAndAccountABARoundTripCannotPublishAnOldReceipt() = runTest {
        var current: AiConversationTitleTarget? = target; var writes = 0
        val gate = CompletableDeferred<Unit>()
        val writer = AiConversationTitleWriting { writes++; gate.await(); AiConversationTitleReceipt(target, "local-document", "New", 100) }
        val coordinator = AiConversationTitleCoordinator(writer) { current }
        val pending = launch(start = CoroutineStart.UNDISPATCHED) { coordinator.rename(request, online = true, visibleTitle = "Old") }
        assertNull(coordinator.rename(request, online = true, visibleTitle = "Old")); assertEquals(1, writes)
        current = target.copy(userId = "B", accountEpoch = 2); coordinator.activate(current)
        current = target.copy(accountEpoch = 3); coordinator.activate(current)
        gate.complete(Unit); pending.join()
        assertEquals(AiConversationTitlePhase.Idle, coordinator.state.value.phase); assertNull(coordinator.state.value.receipt)
    }
    @Test fun cloudConflictAndWrongSourceRetainTheirDistinctFailureFacts() = runTest {
        for (reason in listOf(AiConversationTitleFailure.Conflict, AiConversationTitleFailure.WrongSource)) {
            val coordinator = AiConversationTitleCoordinator(AiConversationTitleWriting {
                throw AiConversationTitleException(reason, if (reason == AiConversationTitleFailure.Conflict) "Other cloud title" else null, commitAcknowledged = true)
            }) { target }
            assertNull(coordinator.rename(request, online = true, visibleTitle = "Old"))
            assertEquals(reason, coordinator.state.value.failure); assertTrue(coordinator.state.value.commitAcknowledged)
            assertEquals(if (reason == AiConversationTitleFailure.Conflict) AiConversationTitlePhase.Conflict else AiConversationTitlePhase.Failed, coordinator.state.value.phase)
        }
    }
    @Test fun invalidOrOfflineInputNeverReachesWriterButVerifiedSuccessCanConfirm() = runTest {
        var writes = 0
        val coordinator = AiConversationTitleCoordinator(AiConversationTitleWriting {
            writes++; AiConversationTitleReceipt(it.target, "local-document", it.newTitle, 100)
        }) { target }
        assertNull(coordinator.rename(request.copy(newTitle = ""), online = true, visibleTitle = "Old"))
        assertNull(coordinator.rename(request, online = false, visibleTitle = "Old")); assertEquals(0, writes)
        assertEquals("New", coordinator.rename(request, online = true, visibleTitle = "Old")?.title)
        assertEquals(AiConversationTitlePhase.Confirmed, coordinator.state.value.phase); assertFalse(coordinator.pending)
    }
}
