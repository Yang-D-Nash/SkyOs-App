package com.nash.skyos.ui.model

import com.nash.skyos.model.chat.SupportChatRepository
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
}
private class MemorySupportRepository : SupportChatRepository {
    val ticket = SupportTicket("t", "Private title", "Private body", "requested", 1, 1, false)
    var changed: (() -> Unit)? = null
    var pending: CompletableDeferred<List<SupportTicket>>? = null
    override fun observeAccountChanges(onChange: () -> Unit): () -> Unit { changed = onChange; return { changed = null } }
    override suspend fun list(mode: String): List<SupportTicket> {
        val response = pending ?: return listOf(ticket)
        return withContext(NonCancellable) { response.await() }
    }
    override suspend fun create(id: String, title: String, body: String, live: Boolean) = Unit
    override suspend fun change(action: String, item: SupportTicket, target: String?) = Unit
    override suspend fun messages(id: String, cursor: Long?) = SupportMessages(emptyList(), null, "requested", false)
    override suspend fun send(id: String, messageId: String, text: String) = Unit
}
