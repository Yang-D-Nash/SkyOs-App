package com.nash.skyos.ui.model

import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.ViewModelStore
import com.nash.skyos.data.ManualFulfillmentAccess
import com.nash.skyos.data.ManualFulfillmentHistory
import com.nash.skyos.data.ManualFulfillmentRecord
import com.nash.skyos.data.ManualFulfillmentRepository
import com.nash.skyos.ui.viewmodel.ManualFulfillmentViewModel
import java.io.IOException
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.NonCancellable
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.test.setMain
import kotlinx.coroutines.withContext
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import com.nash.skyos.ui.viewmodel.ManualFulfillmentFeedback

@OptIn(ExperimentalCoroutinesApi::class)
class ManualFulfillmentViewModelTest {
    @Before fun mainDispatcher() { Dispatchers.setMain(StandardTestDispatcher()) }
    @After fun restoreDispatcher() { Dispatchers.resetMain() }

    @Test fun loadAcknowledgementReleasesMainBusyWhileBothMetadataReadsHang() = runTest {
        val f = FulfillmentFixture(); runCurrent()
        f.repository.loads.single().complete(ManualFulfillmentRecord(revision = 3)); runCurrent()
        assertTrue(f.model.state.value.loaded)
        assertFalse(f.model.state.value.busy)
        assertTrue(f.model.state.value.historyBusy && f.model.state.value.notificationBusy)
        f.model.edit { it.copy(reference = "Draft remains editable") }
        f.model.refreshHistory(); f.model.refreshNotificationStatus(); runCurrent()
        assertEquals(1, f.repository.histories.size)
        assertEquals(1, f.repository.notifications.size)
        assertEquals("Draft remains editable", f.model.state.value.draft.reference)
        f.close(); runCurrent()
    }

    @Test fun explicitMetadataRefreshPreservesDirtyDraftAndNeverLoadsOrSavesTheOrder() = runTest {
        val f = FulfillmentFixture(); runCurrent()
        f.repository.loads.single().complete(ManualFulfillmentRecord()); runCurrent()
        f.repository.settleMetadata(0); runCurrent()
        f.model.edit { it.copy(production = "12.34", tracking = "Unsubmitted tracking") }
        val draft = f.model.state.value.draft
        f.model.refreshHistory(); f.model.refreshNotificationStatus(); runCurrent()
        f.repository.histories[1].complete(listOf(history(0))); f.repository.notifications[1].complete("Current read receipt")
        runCurrent()
        assertEquals(draft, f.model.state.value.draft)
        assertTrue(f.model.state.value.dirty)
        assertTrue(f.model.state.value.loaded)
        assertEquals(0, f.model.state.value.revision)
        assertEquals(1, f.repository.loads.size)
        assertTrue(f.repository.saves.isEmpty())
        f.close(); runCurrent()
    }

    @Test fun saveAcknowledgementIsUsableBeforeAuxiliaryReadsFinish() = runTest {
        val f = FulfillmentFixture(); runCurrent()
        f.repository.loads.single().complete(ManualFulfillmentRecord()); runCurrent()
        f.model.edit { it.copy(status = "ordered", reference = "POD-1") }
        f.model.save(); runCurrent()
        assertTrue(f.model.state.value.busy)
        assertEquals(0, f.repository.saves.single().first.revision)
        f.repository.saves.single().second.complete(1); runCurrent()
        assertFalse(f.model.state.value.busy)
        assertTrue(f.model.state.value.loaded)
        assertEquals(1, f.model.state.value.revision)
        assertEquals("POD-1", f.model.state.value.saved?.reference)
        assertEquals(ManualFulfillmentFeedback.Success, f.model.state.value.feedback)
        assertTrue(f.model.state.value.historyBusy && f.model.state.value.notificationBusy)
        f.model.edit { it.copy(tracking = "Next draft") }
        assertEquals("Next draft", f.model.state.value.draft.tracking)
        assertEquals("", f.model.state.value.saved?.tracking)
        f.close(); runCurrent()
    }

    @Test fun oldRevisionRepliesCannotOverwriteNewMetadataOrClearItsBusyState() = runTest {
        val f = FulfillmentFixture(); runCurrent()
        f.repository.loads.single().complete(ManualFulfillmentRecord()); runCurrent()
        f.model.edit { it.copy(reference = "POD-1") }; f.model.save(); runCurrent()
        f.repository.saves.single().second.complete(1); runCurrent()
        f.repository.histories[1].complete(listOf(history(1))); runCurrent()
        f.repository.histories[0].complete(listOf(history(0)))
        f.repository.notifications[0].complete("Old notification receipt"); runCurrent()
        assertEquals(1, f.model.state.value.history.single().revision)
        assertFalse(f.model.state.value.historyBusy)
        assertTrue(f.model.state.value.notificationBusy)
        assertEquals("Noch nicht geladen.", f.model.state.value.notification)
        f.repository.notifications[1].complete("Fresh notification receipt"); runCurrent()
        assertEquals("Fresh notification receipt", f.model.state.value.notification)
        assertFalse(f.model.state.value.notificationBusy)
        f.close(); runCurrent()
    }

    @Test fun obsoletePermissionDeniedFromBothOldReadLanesCannotInvalidateTheCurrentRevision() = runTest {
        val f = FulfillmentFixture(); runCurrent()
        f.repository.loads.single().complete(ManualFulfillmentRecord()); runCurrent()
        f.model.edit { it.copy(reference = "POD-1") }; f.model.save(); runCurrent()
        f.repository.saves.single().second.complete(1); runCurrent()
        f.repository.histories[0].completeExceptionally(MemoryFulfillmentPermissionDenied())
        f.repository.notifications[0].completeExceptionally(MemoryFulfillmentPermissionDenied()); runCurrent()
        assertFalse(f.model.state.value.invalidated)
        assertTrue(f.model.state.value.loaded)
        assertEquals(1, f.model.state.value.revision)
        assertTrue(f.model.state.value.historyBusy && f.model.state.value.notificationBusy)
        f.repository.histories[1].complete(listOf(history(1)))
        f.repository.notifications[1].complete("Current authorized receipt"); runCurrent()
        assertEquals(1, f.model.state.value.history.single().revision)
        assertEquals("Current authorized receipt", f.model.state.value.notification)
        f.model.edit { it.copy(tracking = "Still editable") }
        assertEquals("Still editable", f.model.state.value.draft.tracking)
        f.close(); runCurrent()
    }

    @Test fun currentPermissionDeniedStillClearsPrivateStateForEitherReadLane() = runTest {
        for (denyHistory in listOf(true, false)) {
            val f = FulfillmentFixture(); runCurrent()
            f.repository.loads.single().complete(ManualFulfillmentRecord()); runCurrent()
            f.model.edit { it.copy(production = "Private draft") }
            if (denyHistory) f.repository.histories.single().completeExceptionally(MemoryFulfillmentPermissionDenied())
            else f.repository.notifications.single().completeExceptionally(MemoryFulfillmentPermissionDenied())
            runCurrent()
            assertTrue(f.model.state.value.invalidated)
            assertFalse(f.model.state.value.loaded || f.model.state.value.busy)
            assertEquals("", f.model.state.value.draft.production)
            assertTrue(f.model.state.value.history.isEmpty())
            assertEquals("Noch nicht geladen.", f.model.state.value.notification)
            f.close(); runCurrent()
        }
    }

    @Test fun readErrorsRetainLastMetadataDraftAndSavedRevision() = runTest {
        val f = FulfillmentFixture(); runCurrent()
        f.repository.loads.single().complete(ManualFulfillmentRecord(revision = 4)); runCurrent()
        f.repository.histories[0].complete(listOf(history(4))); f.repository.notifications[0].complete("Last known receipt"); runCurrent()
        f.model.edit { it.copy(production = "42.00") }
        val draft = f.model.state.value.draft
        f.model.refreshHistory(); f.model.refreshNotificationStatus(); runCurrent()
        f.repository.histories[1].completeExceptionally(IOException("offline"))
        f.repository.notifications[1].completeExceptionally(IOException("offline")); runCurrent()
        assertEquals(draft, f.model.state.value.draft)
        assertEquals(4, f.model.state.value.revision)
        assertEquals(4, f.model.state.value.history.single().revision)
        assertEquals("Last known receipt", f.model.state.value.notification)
        assertNotNull(f.model.state.value.historyMessage)
        assertNotNull(f.model.state.value.notificationMessage)
        assertTrue(f.model.state.value.loaded && f.model.state.value.dirty)
        assertFalse(f.model.state.value.busy || f.model.state.value.historyBusy || f.model.state.value.notificationBusy)
        f.close(); runCurrent()
    }

    @Test fun currentReadCancellationReleasesOnlyItsOwnLane() = runTest {
        val f = FulfillmentFixture(); runCurrent()
        f.repository.loads.single().complete(ManualFulfillmentRecord()); runCurrent()
        f.repository.histories.single().cancel(); runCurrent()
        assertFalse(f.model.state.value.historyBusy)
        assertNotNull(f.model.state.value.historyMessage)
        assertTrue(f.model.state.value.notificationBusy)
        f.repository.notifications.single().cancel(); runCurrent()
        assertFalse(f.model.state.value.notificationBusy)
        assertNotNull(f.model.state.value.notificationMessage)
        assertTrue(f.model.state.value.loaded)
        assertFalse(f.model.state.value.busy)
        f.close(); runCurrent()
    }

    @Test fun uncertainSavePreservesDraftAndAllowsOnlyMetadataInspectionUntilReload() = runTest {
        val f = FulfillmentFixture(); runCurrent()
        f.repository.loads.single().complete(ManualFulfillmentRecord()); runCurrent()
        f.repository.settleMetadata(0); runCurrent()
        f.model.edit { it.copy(reference = "POD-uncertain") }; f.model.save(); runCurrent()
        f.repository.saves.single().second.cancel(); runCurrent()
        assertFalse(f.model.state.value.busy || f.model.state.value.loaded)
        assertEquals("POD-uncertain", f.model.state.value.draft.reference)
        assertEquals(ManualFulfillmentFeedback.Error, f.model.state.value.feedback)
        assertEquals("", f.model.state.value.saved?.reference)
        assertTrue(f.model.state.value.dirty)
        f.model.refreshHistory(); f.model.refreshNotificationStatus(); runCurrent()
        f.repository.histories[1].complete(listOf(history(1))); f.repository.notifications[1].complete("Inspection only"); runCurrent()
        assertFalse(f.model.state.value.loaded)
        assertEquals(0, f.model.state.value.revision)
        assertEquals("", f.model.state.value.saved?.reference)
        assertEquals("POD-uncertain", f.model.state.value.draft.reference)
        assertEquals(1, f.repository.saves.size)
        f.close(); runCurrent()
    }

    @Test fun accountABAClearsPrivateStateAndRejectsLateSaveHistoryAndReceipt() = runTest {
        val f = FulfillmentFixture(); runCurrent()
        f.repository.loads.single().complete(ManualFulfillmentRecord()); runCurrent()
        f.model.edit { it.copy(reference = "Private A", production = "42") }; f.model.save(); runCurrent()
        f.access.invalidate(); f.access.current = true
        f.repository.saves.single().second.complete(1)
        f.repository.histories.single().complete(listOf(history(1)))
        f.repository.notifications.single().complete("Private old receipt"); runCurrent()
        assertTrue(f.model.state.value.invalidated)
        assertFalse(f.model.state.value.loaded || f.model.state.value.busy)
        assertTrue(f.model.state.value.history.isEmpty())
        assertEquals("", f.model.state.value.draft.production)
        assertEquals("", f.model.state.value.draft.reference)
        assertEquals("Noch nicht geladen.", f.model.state.value.notification)
        f.model.refreshHistory(); f.model.refreshNotificationStatus(); runCurrent()
        assertEquals(1, f.repository.histories.size)
        f.close(); runCurrent()
    }

    @Test fun cancelledInitialReadAllowsAnExplicitFreshLoad() = runTest {
        val f = FulfillmentFixture(); runCurrent()
        f.repository.loads.single().cancel(); runCurrent()
        assertFalse(f.model.state.value.busy || f.model.state.value.loaded)
        assertNotNull(f.model.state.value.message)
        f.model.load(); runCurrent()
        f.repository.loads[1].complete(ManualFulfillmentRecord(revision = 2)); runCurrent()
        assertTrue(f.model.state.value.loaded)
        assertEquals(2, f.model.state.value.revision)
        f.close(); runCurrent()
    }

    @Test fun invalidShippingFieldsKeepDraftAndReportAnErrorWithoutSaving() = runTest {
        val f = FulfillmentFixture(); runCurrent()
        f.repository.loads.single().complete(ManualFulfillmentRecord()); runCurrent()
        f.model.edit { it.copy(tracking = "draft-number", trackingURL = "http://invalid.example/track") }
        f.model.save(); runCurrent()
        assertEquals(ManualFulfillmentFeedback.Error, f.model.state.value.feedback)
        assertTrue(f.model.state.value.loaded && f.model.state.value.dirty)
        assertEquals("draft-number", f.model.state.value.draft.tracking)
        assertEquals("", f.model.state.value.saved?.tracking)
        assertTrue(f.repository.saves.isEmpty())
        f.close(); runCurrent()
    }

    private fun history(revision: Int) = ManualFulfillmentHistory(revision, "preparing", "test-owner", 1, "test", "test")
}

private class FulfillmentFixture {
    val repository = MemoryFulfillmentRepository()
    val access = MemoryFulfillmentAccess()
    private val owners = ViewModelStore()
    val model = ViewModelProvider(owners, object : ViewModelProvider.Factory {
        @Suppress("UNCHECKED_CAST")
        override fun <T : ViewModel> create(modelClass: Class<T>): T =
            ManualFulfillmentViewModel("test-order", repository, access, { it is MemoryFulfillmentPermissionDenied }) as T
    })[ManualFulfillmentViewModel::class.java]
    fun close() { owners.clear(); repository.finishPending(); assertEquals(1, access.stops) }
}

private class MemoryFulfillmentPermissionDenied : Exception("Memory permission denied")

private class MemoryFulfillmentAccess : ManualFulfillmentAccess {
    var current = true
    var stops = 0
    private var observer: (() -> Unit)? = null
    override fun isCurrent() = current
    override fun observe(scope: CoroutineScope, onInvalidated: () -> Unit): () -> Unit {
        observer = onInvalidated
        return { observer = null; stops++ }
    }
    fun invalidate() { current = false; observer?.invoke() }
}

private class MemoryFulfillmentRepository : ManualFulfillmentRepository {
    val loads = mutableListOf<CompletableDeferred<ManualFulfillmentRecord>>()
    val saves = mutableListOf<Pair<ManualFulfillmentRecord, CompletableDeferred<Int>>>()
    val histories = mutableListOf<CompletableDeferred<List<ManualFulfillmentHistory>>>()
    val notifications = mutableListOf<CompletableDeferred<String>>()
    private suspend fun <T> reply(pending: CompletableDeferred<T>): T = withContext(NonCancellable) { pending.await() }
    override suspend fun load(orderID: String): ManualFulfillmentRecord = reply(CompletableDeferred<ManualFulfillmentRecord>().also { loads += it })
    override suspend fun save(orderID: String, record: ManualFulfillmentRecord): Int = reply(CompletableDeferred<Int>().also { saves += record to it })
    override suspend fun history(orderID: String): List<ManualFulfillmentHistory> = reply(CompletableDeferred<List<ManualFulfillmentHistory>>().also { histories += it })
    override suspend fun notificationStatus(orderID: String): String = reply(CompletableDeferred<String>().also { notifications += it })
    fun settleMetadata(index: Int) { histories[index].complete(emptyList()); notifications[index].complete("Memory receipt") }
    fun finishPending() {
        loads.forEach { if (!it.isCompleted) it.complete(ManualFulfillmentRecord()) }
        saves.forEach { if (!it.second.isCompleted) it.second.complete(it.first.revision + 1) }
        histories.forEach { if (!it.isCompleted) it.complete(emptyList()) }
        notifications.forEach { if (!it.isCompleted) it.complete("Disposed memory reply") }
    }
}
