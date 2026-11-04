package com.nash.skyos.ui.model

import com.nash.skyos.model.chat.AppNotificationItem
import com.nash.skyos.model.chat.AppNotificationPage
import com.nash.skyos.model.chat.AppNotificationRepository
import com.nash.skyos.model.chat.AppNotificationTarget
import com.nash.skyos.ui.viewmodel.AppNotificationViewModel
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
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test

@OptIn(ExperimentalCoroutinesApi::class)
class AppNotificationRecoveryTest {
    @Before fun setup() { Dispatchers.setMain(StandardTestDispatcher()) }
    @After fun teardown() { Dispatchers.resetMain() }

    @Test fun failedReadKeepsUnreadAndOffersResolvedTargetExactlyOnce() = runTest {
        val source = MemoryNotificationRepository()
        val model = AppNotificationViewModel(source)
        model.load(); runCurrent()
        source.failRead = true
        var navigations = 0
        model.open("event") { navigations++ }; runCurrent()
        assertEquals(0, navigations)
        assertNotNull(model.state.value.readWarning)
        assertFalse(model.state.value.items.single().read)
        assertEquals("order", model.takePendingTarget()?.reference)
        assertNull(model.takePendingTarget())
        assertNull(model.state.value.readWarning)
        assertEquals(1, source.resolveCount)
        assertEquals(1, source.readCount)
        source.failRead = false
        model.open("event") { navigations++ }; runCurrent()
        assertEquals(1, navigations)
        assertTrue(model.state.value.items.single().read)
    }

    @Test fun failedResolutionNeverMarksReadOrOffersDestination() = runTest {
        val source = MemoryNotificationRepository().apply { failResolve = true }
        val model = AppNotificationViewModel(source)
        model.open("event") { error("No authorized destination") }; runCurrent()
        assertNotNull(model.state.value.error)
        assertEquals(0, source.readCount)
        assertNull(model.takePendingTarget())
    }

    @Test fun staleFinallyCannotReleaseNewBusyOrPublishError() = runTest {
        val source = MemoryNotificationRepository()
        val old = CompletableDeferred<AppNotificationPage>()
        source.loadGate = old
        val model = AppNotificationViewModel(source)
        model.load(); runCurrent()
        model.clearPrivateState(); model.beginPresentation()
        val fresh = CompletableDeferred<AppNotificationPage>()
        source.loadGate = fresh
        model.load(); runCurrent()
        old.completeExceptionally(IllegalStateException("Old response")); runCurrent()
        assertTrue(model.state.value.busy)
        assertNull(model.state.value.error)
        assertTrue(model.state.value.items.isEmpty())
        fresh.complete(source.page); runCurrent()
        assertTrue(model.state.value.loaded)
        assertFalse(model.state.value.busy)
        assertEquals("event", model.state.value.items.single().id)
    }

    @Test fun accountAbaAndDisposalInvalidatePendingAndLateOpenCallbacks() = runTest {
        val source = MemoryNotificationRepository().apply { failRead = true }
        var canonicalUid = "A"
        var canonicalEpoch = 1
        val model = AppNotificationViewModel(source) { canonicalUid == "A" && canonicalEpoch == 1 }
        model.open("event") { error("Read was not acknowledged") }; runCurrent()
        canonicalUid = "B"; canonicalEpoch = 2
        model.open("event") { error("Wrong account") }; runCurrent()
        canonicalUid = "A"; canonicalEpoch = 3
        assertNull(model.takePendingTarget())
        val calls = source.resolveCount
        model.open("event") { error("Retired login") }; runCurrent()
        assertEquals(calls, source.resolveCount)
        model.clearPrivateState()
        assertTrue(model.state.value.items.isEmpty())
        assertNull(model.state.value.readWarning)

        val delayed = MemoryNotificationRepository()
        val gate = CompletableDeferred<AppNotificationTarget>()
        delayed.resolveGate = gate
        val retired = AppNotificationViewModel(delayed)
        var navigations = 0
        retired.open("event") { navigations++ }; runCurrent()
        retired.clearPrivateState()
        gate.complete(AppNotificationTarget("order", "old", null)); runCurrent()
        assertEquals(0, navigations)
        assertEquals(0, delayed.readCount)
        val loadCalls = delayed.loadCount
        retired.load(); runCurrent()
        assertEquals(loadCalls, delayed.loadCount)
    }

    @Test fun preferenceDraftSurvivesPagingAndBlockedReload() = runTest {
        val source = MemoryNotificationRepository()
        val model = AppNotificationViewModel(source)
        model.load(); runCurrent()
        model.change("chats", true)
        val before = source.loadCount
        model.load(); runCurrent()
        assertEquals(before, source.loadCount)
        assertTrue(model.state.value.hasUnsavedPreferences)
        model.load(true); runCurrent()
        assertEquals(true, model.state.value.preferences["chats"])
        assertTrue(model.state.value.hasUnsavedPreferences)
        model.save(); runCurrent()
        assertFalse(model.state.value.hasUnsavedPreferences)
    }
}

private class MemoryNotificationRepository : AppNotificationRepository {
    val page = AppNotificationPage(listOf(AppNotificationItem("event", "Update", "Details", "orders", "order", 1, false)),
        mapOf("chats" to false, "orders" to false, "support" to false), 1, true, "next")
    var failRead = false
    var failResolve = false
    var loadGate: CompletableDeferred<AppNotificationPage>? = null
    var resolveGate: CompletableDeferred<AppNotificationTarget>? = null
    var loadCount = 0
    var resolveCount = 0
    var readCount = 0
    override suspend fun load(before: String?): AppNotificationPage {
        loadCount++
        return loadGate?.let { withContext(NonCancellable) { it.await() } } ?: page
    }
    override suspend fun save(preferences: Map<String, Boolean>, revision: Int) = revision + 1
    override suspend fun resolve(id: String): AppNotificationTarget {
        resolveCount++
        check(!failResolve) { "Simulated unavailable target" }
        return resolveGate?.let { withContext(NonCancellable) { it.await() } } ?: AppNotificationTarget("order", "order", null)
    }
    override suspend fun markRead(id: String) { readCount++; check(!failRead) { "Simulated read failure" } }
}
