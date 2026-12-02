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
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.setMain
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Assert.fail
import org.junit.Before
import org.junit.Test

@OptIn(ExperimentalCoroutinesApi::class)
class ModerationWriteRecoveryTest {
    @Before fun setup() { Dispatchers.setMain(StandardTestDispatcher()) }
    @After fun teardown() { Dispatchers.resetMain() }
    @Test fun acknowledgedDecisionCompletesOnceEvenWhenFollowingListReadFails() = runTest {
        val source = MemoryModerationRepository(); val model = ChatAdministrationViewModel(source)
        model.open("first"); runCurrent()
        source.failList = true
        var completed = 0
        model.resolve("dismiss", "checked", source.report("first")) { completed++ }; runCurrent()
        model.resolve("dismiss", "checked", source.report("first")) { completed++ }; runCurrent()
        assertEquals(1, source.writes.size)
        source.writes.single().second.complete(Unit); runCurrent()
        assertEquals(1, completed); assertTrue(model.state.value.resolutionConfirmed)
        assertNull(model.state.value.detail); assertNotNull(model.state.value.error); assertFalse(model.state.value.busy)
        model.reports(); runCurrent()
        assertFalse(model.state.value.resolutionConfirmed)
    }
    @Test fun changedReportAndBlankNoteNeverReachWriteTransport() = runTest {
        val source = MemoryModerationRepository(); val model = ChatAdministrationViewModel(source)
        model.open("first"); runCurrent()
        model.resolve("dismiss", "checked", source.report("first").copy(revision = 2)) { fail("No receipt") }; runCurrent()
        assertTrue(source.writes.isEmpty()); assertNotNull(model.state.value.error)
        model.resolve("dismiss", " ", source.report("first")) { fail("No receipt") }; runCurrent()
        assertTrue(source.writes.isEmpty()); assertNotNull(model.state.value.error)
    }
    @Test fun oldWriteAfterAccountResetCannotCloseOrRepaintTheNewReport() = runTest {
        val source = MemoryModerationRepository(); val model = ChatAdministrationViewModel(source)
        model.open("old"); runCurrent()
        var completed = 0
        model.resolve("suspend", "old note", source.report("old")) { completed++ }; runCurrent()
        source.changed?.invoke()
        model.open("new"); runCurrent()
        source.writes.single().second.complete(Unit); runCurrent()
        assertEquals(0, completed); assertEquals("new", model.state.value.detail?.id)
        assertFalse(model.state.value.resolutionConfirmed || model.state.value.busy)
        assertEquals(1L, model.state.value.accessRevision)
    }
}

private class MemoryModerationRepository : ChatAdministrationRepository {
    var changed: (() -> Unit)? = null
    var failList = false
    val writes = mutableListOf<Pair<ChatReport, CompletableDeferred<Unit>>>()
    fun report(id: String) = ChatReport(id, "Test", "open", 3, 1, null, null, emptyList())
    override fun observeAccessChanges(onChange: () -> Unit): () -> Unit { changed = onChange; return { changed = null } }
    override suspend fun detail(id: String) = report(id)
    override suspend fun reports(cursor: String?): ChatPage<ChatReport> {
        check(!failList) { "Memory list failure" }
        return ChatPage(emptyList(), null)
    }
    override suspend fun resolve(report: ChatReport, decision: String, note: String) {
        val pending = CompletableDeferred<Unit>(); writes += report to pending
        withContext(NonCancellable) { pending.await() }
    }
    override suspend fun operations(action: String, revision: Long?, policy: Map<String, Long>?, note: String?): ChatOperations = error("No operations expected")
}
