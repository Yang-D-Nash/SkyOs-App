package com.nash.skyos.ui.model

import com.nash.skyos.model.chat.SupportChatRepository
import com.nash.skyos.model.chat.ChatMessage
import com.nash.skyos.model.chat.SupportMessages
import com.nash.skyos.model.chat.SupportTicket
import com.nash.skyos.ui.viewmodel.SupportChatViewModel
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.NonCancellable
import kotlinx.coroutines.withContext
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.test.setMain
import org.junit.After
import org.junit.Assert.assertFalse
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test

@OptIn(ExperimentalCoroutinesApi::class)
class SupportSessionResetTest {
    @Before fun setup() { Dispatchers.setMain(StandardTestDispatcher()) }
    @After fun teardown() { Dispatchers.resetMain() }
    @Test fun retainedModelClearsTicketsAndSelection() = runTest {
        val source = MemorySupportRepository()
        val model = SupportChatViewModel(source, "listMine")
        model.load(); runCurrent()
        assertTrue(model.state.value.loaded)
        model.open(source.ticket); runCurrent()
        source.changed?.invoke(); runCurrent()
        assertFalse(model.state.value.loaded)
        assertTrue(model.state.value.items.isEmpty())
        assertTrue(model.state.value.selected == null && !model.state.value.canSend)
        model.load(); runCurrent()
        assertTrue(model.state.value.loaded)
    }
    @Test fun delayedOldListCannotReplaceNewSessionOrReleaseBusy() = runTest {
        val source = MemorySupportRepository()
        val old = CompletableDeferred<List<SupportTicket>>()
        source.pending = old
        val model = SupportChatViewModel(source, "listMine")
        model.load(); runCurrent()
        source.changed?.invoke()
        val fresh = CompletableDeferred<List<SupportTicket>>()
        source.pending = fresh
        model.load(); runCurrent()
        old.complete(listOf(source.ticket)); runCurrent()
        assertTrue(model.state.value.items.isEmpty() && model.state.value.busy)
        fresh.complete(emptyList()); runCurrent()
        assertFalse(model.state.value.busy)
        assertTrue(model.state.value.loaded && model.state.value.items.isEmpty())
    }
    @Test fun acknowledgedCreateSurvivesListRefreshFailureWithoutRequestingResubmission() = runTest {
        val source = MemorySupportRepository()
        source.listFailure = true
        val model = SupportChatViewModel(source, "listMine")
        var completions = 0
        model.create("Help", "Question", false) { completions++ }; runCurrent()
        assertEquals(1, completions)
        assertEquals(1, source.createdIDs.size)
        assertFalse(model.state.value.busy)
        assertTrue(model.state.value.error.orEmpty().contains("Anfrage gesendet"))
        source.listFailure = false
        model.load(); runCurrent()
        assertTrue(model.state.value.loaded)
        assertEquals(1, source.createdIDs.size)
    }
    @Test fun unacknowledgedCreateRetainsIdForExplicitRetry() = runTest {
        val source = MemorySupportRepository()
        source.writeFailure = true
        val model = SupportChatViewModel(source, "listMine")
        var completions = 0
        model.create("Help", "Question", false) { completions++ }; runCurrent()
        assertEquals(0, completions)
        assertNotNull(model.state.value.error)
        source.writeFailure = false
        model.create("Help", "Question", false) { completions++ }; runCurrent()
        assertEquals(1, completions)
        assertEquals(2, source.createdIDs.size)
        assertEquals(source.createdIDs[0], source.createdIDs[1])
    }
    @Test fun duplicateCreateAndLateAccountReplyCannotClearTheNewDraft() = runTest {
        val source = MemorySupportRepository()
        val write = CompletableDeferred<Unit>()
        source.createGate = write
        val model = SupportChatViewModel(source, "listMine")
        var completions = 0
        model.create("Help", "Question", false) { completions++ }; runCurrent()
        model.create("Help", "Question", false) { completions++ }; runCurrent()
        assertEquals(1, source.createdIDs.size)
        source.changed?.invoke(); runCurrent()
        write.complete(Unit); runCurrent()
        assertEquals(0, completions)
        assertFalse(model.state.value.busy)
        assertFalse(model.state.value.loaded)
        assertTrue(model.state.value.items.isEmpty())
    }
    @Test fun failedTranscriptReadRevokesTheOldWindowAndRequiresExplicitReloadBeforeSend() = runTest {
        val source = MemorySupportRepository()
        source.messagePage = SupportMessages(listOf(ChatMessage("old", "Private", false, 1)), 42, "in_progress", true)
        val model = SupportChatViewModel(source, "listMine")
        model.open(source.ticket); runCurrent()
        assertTrue(model.state.value.canSend && model.state.value.messages.isNotEmpty())
        source.messageFailure = true
        model.messages(); runCurrent()
        assertFalse(model.state.value.canSend)
        assertTrue(model.state.value.messages.isEmpty() && model.state.value.cursor == null)
        assertNotNull(model.state.value.error)
        model.send("Do not send") {}; runCurrent()
        assertTrue(source.sentIDs.isEmpty())
        source.messageFailure = false
        model.messages(); runCurrent()
        assertTrue(model.state.value.canSend)
    }
    @Test fun ambiguousSendRetainsItsIDWhileTranscriptAccessMustBeReloaded() = runTest {
        val source = MemorySupportRepository()
        source.messagePage = SupportMessages(emptyList(), 42, "in_progress", true)
        val model = SupportChatViewModel(source, "listMine")
        model.open(source.ticket); runCurrent()
        source.sendFailure = true
        var completions = 0
        model.send("Hello") { completions++ }; runCurrent()
        assertEquals(0, completions)
        assertFalse(model.state.value.canSend)
        assertTrue(model.state.value.messages.isEmpty() && model.state.value.cursor == null)
        source.sendFailure = false
        model.messages(); runCurrent()
        model.send("Hello") { completions++ }; runCurrent()
        assertEquals(1, completions)
        assertEquals(2, source.sentIDs.size)
        assertEquals(source.sentIDs[0], source.sentIDs[1])
    }
    @Test fun leavingDuringReadCannotRestoreTheClosedTranscript() = runTest {
        val source = MemorySupportRepository()
        val response = CompletableDeferred<SupportMessages>(); source.messageGate = response
        val model = SupportChatViewModel(source, "listMine")
        model.open(source.ticket); runCurrent()
        assertTrue(model.state.value.busy)
        model.back()
        assertNull(model.state.value.selected)
        response.complete(SupportMessages(listOf(ChatMessage("late", "Private", false, 2)), 42, "in_progress", true)); runCurrent()
        assertNull(model.state.value.selected); assertNull(model.state.value.cursor)
        assertTrue(model.state.value.messages.isEmpty()); assertFalse(model.state.value.canSend || model.state.value.busy)
    }
    @Test fun delayedOldReadFailureCannotClearTheNewAccountsWindowOrReleaseBusy() = runTest {
        val source = MemorySupportRepository()
        val old = CompletableDeferred<SupportMessages>()
        source.messageGate = old
        val model = SupportChatViewModel(source, "listMine")
        model.open(source.ticket); runCurrent()
        source.changed?.invoke()
        val fresh = CompletableDeferred<SupportMessages>()
        source.messageGate = fresh
        model.open(source.ticket); runCurrent()
        old.completeExceptionally(IllegalStateException("Old denied read")); runCurrent()
        assertTrue(model.state.value.busy)
        assertTrue(model.state.value.error == null)
        fresh.complete(SupportMessages(listOf(ChatMessage("fresh", "New", false, 2)), null, "in_progress", true)); runCurrent()
        assertTrue(model.state.value.canSend)
        assertEquals(listOf("fresh"), model.state.value.messages.map { it.id })
        assertFalse(model.state.value.busy)
    }
}
private class MemorySupportRepository : SupportChatRepository {
    val ticket = SupportTicket("t", "Private title", "Private body", "requested", 1, 1, false)
    var changed: (() -> Unit)? = null
    var pending: CompletableDeferred<List<SupportTicket>>? = null
    var createGate: CompletableDeferred<Unit>? = null
    var listFailure = false
    var writeFailure = false
    var messageFailure = false
    var sendFailure = false
    var messageGate: CompletableDeferred<SupportMessages>? = null
    var messagePage = SupportMessages(emptyList(), null, "requested", false)
    val createdIDs = mutableListOf<String>()
    val sentIDs = mutableListOf<String>()
    override fun observeAccountChanges(onChange: () -> Unit): () -> Unit { changed = onChange; return { changed = null } }
    override suspend fun list(mode: String): List<SupportTicket> {
        check(!listFailure) { "Simulated list failure" }
        val response = pending ?: return listOf(ticket)
        return withContext(NonCancellable) { response.await() }
    }
    override suspend fun create(id: String, title: String, body: String, live: Boolean) {
        createdIDs += id
        createGate?.let { withContext(NonCancellable) { it.await() } }
        check(!writeFailure) { "Simulated ambiguous write failure" }
    }
    override suspend fun change(action: String, item: SupportTicket, target: String?) = Unit
    override suspend fun messages(id: String, cursor: Long?): SupportMessages {
        val page = messageGate?.let { withContext(NonCancellable) { it.await() } } ?: messagePage
        check(!messageFailure) { "Simulated denied read" }
        return page
    }
    override suspend fun send(id: String, messageId: String, text: String) {
        sentIDs += messageId
        check(!sendFailure) { "Simulated ambiguous send" }
    }
}
