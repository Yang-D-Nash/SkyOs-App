package com.nash.skyos.ui.model

import com.nash.skyos.model.chat.ChatMessage
import com.nash.skyos.model.chat.ChatPage
import com.nash.skyos.model.chat.ChatProfile
import com.nash.skyos.model.chat.ChatSummary
import com.nash.skyos.model.chat.DirectChatRepository
import com.nash.skyos.ui.viewmodel.DirectChatViewModel
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.NonCancellable
import kotlinx.coroutines.withContext
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.flow.MutableSharedFlow
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.test.setMain
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test

@OptIn(ExperimentalCoroutinesApi::class)
class DirectChatCancellationTest {
    @Before fun mainDispatcher() { Dispatchers.setMain(StandardTestDispatcher()) }
    @After fun restoreDispatcher() { Dispatchers.resetMain() }

    @Test fun firstServerPageDoesNotWaitForDuplicateCallableInbox() = runTest {
        val repository = MemoryChatRepository()
        val model = DirectChatViewModel(repository)
        model.visibility(true); model.load(); runCurrent()
        assertTrue(model.state.value.ready)
        assertFalse(model.state.value.busy)
        assertFalse(model.state.value.inboxLoaded)
        assertTrue(model.state.value.inboxLoading)
        assertEquals(1, repository.profileCalls)
        assertEquals(0, repository.inboxCalls)
        model.connect(); model.connect(); runCurrent()
        assertEquals(1, repository.inboxes.size)
        repository.inboxes.single().emit(Result.success(ChatPage(emptyList(), null)))
        runCurrent()
        assertTrue(model.state.value.inboxLoaded)
        assertFalse(model.state.value.inboxLoading)
        model.visibility(false)
    }

    @Test fun initialTimeoutHasExplicitBoundedManualFallback() = runTest {
        val repository = MemoryChatRepository()
        val model = DirectChatViewModel(repository)
        model.visibility(true); model.load(); runCurrent()
        advanceTimeBy(15001); runCurrent()
        assertFalse(model.state.value.inboxLoading)
        assertFalse(model.state.value.inboxLoaded)
        assertNotNull(model.state.value.liveError)
        assertEquals(0, repository.inboxCalls)
        repository.inboxFailure = true
        model.refreshInbox(); runCurrent()
        assertFalse(model.state.value.inboxLoaded)
        assertNotNull(model.state.value.error)
        repository.inboxFailure = false
        model.refreshInbox(); runCurrent()
        assertEquals(2, repository.inboxCalls)
        assertTrue(model.state.value.inboxLoaded)
        assertFalse(model.state.value.busy)
        assertEquals(1, repository.inboxes.size)
        model.visibility(false)
    }

    @Test fun accountChangeDuringFirstSnapshotClearsLoadingAndRejectsOldStream() = runTest {
        val repository = MemoryChatRepository()
        val model = DirectChatViewModel(repository)
        model.visibility(true); model.load(); runCurrent()
        val old = repository.inboxes.single()
        repository.accountChanged?.invoke(); runCurrent()
        assertFalse(model.state.value.ready)
        assertFalse(model.state.value.inboxLoading)
        assertFalse(model.state.value.inboxLoaded)
        old.emit(Result.success(ChatPage(listOf(ChatSummary("old", ChatProfile("peer", "Old"), "active", false, 1)), null)))
        runCurrent()
        assertTrue(model.state.value.chats.isEmpty())
        assertEquals(null, model.state.value.profile)
        model.visibility(false)
    }

    @Test fun disabledOrMissingProfileDoesNotSubscribeOrReadInbox() = runTest {
        val repository = MemoryChatRepository()
        repository.profileValue = ChatProfile("test_22", "Test", disabled = true)
        val model = DirectChatViewModel(repository)
        model.visibility(true); model.load(); runCurrent()
        assertTrue(model.state.value.ready)
        assertTrue(repository.inboxes.isEmpty())
        assertEquals(0, repository.inboxCalls)
        repository.profileValue = null
        model.load(); runCurrent()
        assertEquals(null, model.state.value.profile)
        assertFalse(model.state.value.inboxLoaded)
        assertTrue(repository.inboxes.isEmpty())
        model.visibility(false)
    }

    @Test fun cancellationIgnoringOldReplyCannotRepopulateReusedModel() = runTest {
        val repository = MemoryChatRepository()
        val old = CompletableDeferred<ChatProfile?>()
        repository.profileRead = old; repository.ignoreCancellation = true
        val model = DirectChatViewModel(repository)
        model.load(); runCurrent()
        repository.accountChanged?.invoke()
        val fresh = CompletableDeferred<ChatProfile?>()
        repository.profileRead = fresh; repository.ignoreCancellation = false
        model.load(); runCurrent()
        old.complete(ChatProfile("old_a", "Old A")); runCurrent()
        assertEquals(null, model.state.value.profile)
        assertTrue(model.state.value.busy)
        fresh.complete(ChatProfile("new_a", "New A")); runCurrent()
        assertEquals("new_a", model.state.value.profile?.handle)
        assertFalse(model.state.value.busy)
        model.disconnect()
    }

    @Test fun accountChangeErasesPrivateStateButNavigationDoesNot() = runTest {
        val repository = MemoryChatRepository()
        val model = DirectChatViewModel(repository)
        model.load(); runCurrent()
        model.open(ChatSummary("chat", ChatProfile("peer", "Peer"), "active", false, 1)); runCurrent()
        model.updateDraft("chat", "Private text")
        model.visibility(false)
        assertEquals("Private text", model.state.value.drafts["chat"])
        repository.accountChanged?.invoke(); runCurrent()
        assertTrue(model.state.value.drafts.isEmpty())
        assertTrue(model.state.value.chats.isEmpty())
        assertTrue(model.state.value.messages.isEmpty())
        assertEquals(null, model.state.value.profile)
        assertEquals(null, model.state.value.selected)
        assertFalse(model.state.value.ready)
        repository.profileRead = null
        model.load(); runCurrent()
        assertTrue(model.state.value.ready)
    }

    @Test fun oldCancelledReadCannotClearBusyOfReusedModel() = runTest {
        val repository = MemoryChatRepository()
        val old = CompletableDeferred<ChatProfile?>()
        repository.profileRead = old
        val model = DirectChatViewModel(repository)
        model.load(); runCurrent()
        repository.accountChanged?.invoke()
        val fresh = CompletableDeferred<ChatProfile?>()
        repository.profileRead = fresh
        model.load(); runCurrent()
        assertTrue(model.state.value.busy)
        assertEquals(null, model.state.value.profile)
        fresh.complete(ChatProfile("new_a", "New A")); runCurrent()
        assertEquals("new_a", model.state.value.profile?.handle)
        assertFalse(model.state.value.busy)
        model.disconnect()
    }

    @Test fun cancelledProfileReadReleasesBusyAndAllowsRetry() = runTest {
        val repository = MemoryChatRepository()
        val pending = CompletableDeferred<ChatProfile?>()
        repository.profileRead = pending
        val model = DirectChatViewModel(repository)
        model.load(); runCurrent()
        assertTrue(model.state.value.busy)
        pending.cancel(); runCurrent()
        assertFalse(model.state.value.busy)
        assertFalse(model.state.value.ready)
        repository.profileRead = null
        model.load(); runCurrent()
        assertTrue(model.state.value.ready)
        assertEquals("test_22", model.state.value.profile?.handle)
        model.disconnect()
    }

    @Test fun listenerFailureRejectsOldStreamsAndRetainsDraft() = runTest {
        val repository = MemoryChatRepository()
        val model = DirectChatViewModel(repository)
        val chat = ChatSummary("test-chat", ChatProfile("peer_22", "Peer"), "active", false, 1)
        model.load(); runCurrent()
        model.open(chat); runCurrent()
        model.visibility(true); runCurrent()
        model.updateDraft(chat.id, "Unsent text")
        val oldInbox = repository.inboxes.last()
        val oldMessages = repository.messages.last()
        oldMessages.emit(Result.success(ChatPage(listOf(ChatMessage("m", "Hello", false, 1)), null)))
        runCurrent(); assertTrue(model.state.value.live)
        oldInbox.emit(Result.failure(IllegalStateException("offline")))
        runCurrent()
        assertFalse(model.state.value.live)
        assertNotNull(model.state.value.liveError)
        model.connect(); runCurrent()
        oldMessages.emit(Result.success(ChatPage(listOf(ChatMessage("stale", "Old", false, 1)), null)))
        runCurrent(); assertTrue(model.state.value.messages.isEmpty())
        repository.messages.last().emit(Result.success(ChatPage(listOf(ChatMessage("new", "New", false, 2)), null)))
        runCurrent()
        assertTrue(model.state.value.live)
        assertEquals("new", model.state.value.messages.single().id)
        assertEquals("Unsent text", model.state.value.drafts[chat.id])
        model.visibility(false)
        runCurrent()
    }
}

private class MemoryChatRepository : DirectChatRepository {
    var accountChanged: (() -> Unit)? = null
    override fun observeAccountChanges(onChange: () -> Unit): () -> Unit {
        accountChanged = onChange
        return { accountChanged = null }
    }
    var profileRead: CompletableDeferred<ChatProfile?>? = null
    var profileValue: ChatProfile? = ChatProfile("test_22", "Test")
    var profileCalls = 0
    var inboxCalls = 0
    var inboxFailure = false
    var ignoreCancellation = false
    val inboxes = mutableListOf<MutableSharedFlow<Result<ChatPage<ChatSummary>>>>()
    val messages = mutableListOf<MutableSharedFlow<Result<ChatPage<ChatMessage>>>>()
    override suspend fun profile(): ChatProfile? {
        profileCalls++
        val pending = profileRead ?: return profileValue
        return if (ignoreCancellation) withContext(NonCancellable) { pending.await() } else pending.await()
    }
    override suspend fun setup(handle: String, name: String) = Unit
    override suspend fun inbox(cursor: String?): ChatPage<ChatSummary> {
        inboxCalls++
        check(!inboxFailure) { "Simulated offline read" }
        return ChatPage(emptyList(), null)
    }
    override suspend fun messages(id: String, cursor: String?) = ChatPage<ChatMessage>(emptyList(), null)
    override suspend fun request(handle: String) = Unit
    override suspend fun send(id: String, text: String, messageId: String) = messageId
    override suspend fun act(action: String, id: String, reason: String?) = Unit
    override fun liveInbox() = MutableSharedFlow<Result<ChatPage<ChatSummary>>>(extraBufferCapacity = 8).also { inboxes += it }
    override fun liveMessages(id: String) = MutableSharedFlow<Result<ChatPage<ChatMessage>>>(extraBufferCapacity = 8).also { messages += it }
}
