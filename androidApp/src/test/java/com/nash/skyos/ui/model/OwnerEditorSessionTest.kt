package com.nash.skyos.ui.model

import com.nash.skyos.model.chat.ChatAdministrationRepository
import com.nash.skyos.model.chat.ChatOperations
import com.nash.skyos.model.chat.ChatPage
import com.nash.skyos.model.chat.ChatReport
import com.nash.skyos.ui.viewmodel.ChatAdministrationViewModel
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
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test

@OptIn(ExperimentalCoroutinesApi::class)
class OwnerEditorSessionTest {
    @Before fun setup() { Dispatchers.setMain(StandardTestDispatcher()) }
    @After fun teardown() { Dispatchers.resetMain() }
    @Test fun accessResetClearsReportsAndPrivateSelection() = runTest {
        val source = MemoryAdministration()
        val model = ChatAdministrationViewModel(source)
        model.reports(); runCurrent()
        model.open("report"); runCurrent()
        model.operations(); runCurrent()
        assertTrue(model.state.value.reports.isNotEmpty())
        source.changed?.invoke(); runCurrent()
        assertTrue(model.state.value.reports.isEmpty())
        assertNull(model.state.value.detail)
        assertNull(model.state.value.operations)
        assertNull(model.state.value.cursor)
        assertFalse(model.state.value.busy || model.state.value.loaded)
    }
    @Test fun lateSaveCannotSetSnapshotOrInvokeSuccessInNewSession() = runTest {
        val source = MemoryAdministration()
        val model = ChatAdministrationViewModel(source)
        model.operations(); runCurrent()
        val old = CompletableDeferred<ChatOperations>()
        source.reply = old
        var completed = false
        model.operations("policy", note = "test") { completed = true }; runCurrent()
        source.changed?.invoke()
        val fresh = CompletableDeferred<ChatOperations>()
        source.reply = fresh
        model.operations(); runCurrent()
        old.complete(source.snapshot(2)); runCurrent()
        assertFalse(completed)
        assertNull(model.state.value.operations)
        assertTrue(model.state.value.busy)
        fresh.complete(source.snapshot(3)); runCurrent()
        assertEquals(3L, model.state.value.operations?.revision)
        assertFalse(model.state.value.busy)
    }
}
private class MemoryAdministration : ChatAdministrationRepository {
    var changed: (() -> Unit)? = null
    var reply: CompletableDeferred<ChatOperations>? = null
    private val report = ChatReport("report", "Private reason", "pending", 1, 1, null, null, emptyList())
    fun snapshot(revision: Long) = ChatOperations(revision, true, true, true, false, "test", 0, null, null, emptyMap())
    override fun observeAccessChanges(onChange: () -> Unit): () -> Unit { changed = onChange; return { changed = null } }
    override suspend fun reports(cursor: String?) = ChatPage(listOf(report), "private-cursor")
    override suspend fun detail(id: String) = report
    override suspend fun resolve(report: ChatReport, decision: String, note: String) = Unit
    override suspend fun operations(action: String, revision: Long?, policy: Map<String, Long>?, note: String?): ChatOperations {
        val pending = reply ?: return snapshot(1)
        return withContext(NonCancellable) { pending.await() }
    }
}
