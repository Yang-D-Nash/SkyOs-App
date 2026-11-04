package com.nash.skyos.ui.model

import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.ViewModelStore
import com.nash.skyos.model.chat.ChatMessage
import com.nash.skyos.model.chat.ChatPage
import com.nash.skyos.model.chat.ChatProfile
import com.nash.skyos.model.chat.ChatSummary
import com.nash.skyos.model.chat.DirectChatRepository
import com.nash.skyos.ui.viewmodel.DirectChatViewModel
import com.nash.skyos.ui.viewmodel.DirectChatWorkspaceAccount
import com.nash.skyos.ui.viewmodel.DirectChatWorkspaceViewModel
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.flow.emptyFlow
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.test.setMain
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotSame
import org.junit.Assert.assertNull
import org.junit.Assert.assertSame
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test

@OptIn(ExperimentalCoroutinesApi::class)
class DirectChatWorkspaceTest {
    @Before fun mainDispatcher() { Dispatchers.setMain(StandardTestDispatcher()) }
    @After fun restoreDispatcher() { Dispatchers.resetMain() }

    @Test fun bindingDoesNotCreateOrLoadUntilAnEntryRequestsTheSharedModel() = runTest {
        val fixture = WorkspaceFixture()
        fixture.owner.bindCurrentAccount()
        assertTrue(fixture.repositories.isEmpty())
        val main = fixture.owner.model(fixture.account)!!
        val notification = fixture.owner.model(fixture.account)!!
        assertSame(main, notification)
        assertEquals(1, fixture.repositories.size)
        assertEquals(0, fixture.repositories.single().profileCalls)
        main.loadIfNeeded(); runCurrent()
        notification.loadIfNeeded(); runCurrent()
        assertEquals(1, fixture.repositories.single().profileCalls)
        fixture.close()
    }

    @Test fun staleDestinationCannotRebindTheOwnerBackToItsAccount() = runTest {
        val fixture = WorkspaceFixture()
        fixture.owner.bindCurrentAccount()
        val oldAccount = fixture.account!!
        val old = fixture.owner.model(oldAccount)!!
        old.loadIfNeeded(); runCurrent()
        fixture.account = DirectChatWorkspaceAccount("B", 2)
        assertNull(fixture.owner.model(oldAccount))
        fixture.owner.bindCurrentAccount()
        assertNull(old.state.value.profile)
        assertFalse(old.state.value.ready)
        assertEquals(1, fixture.repositories.single().observationStops)
        assertNull(fixture.owner.model(oldAccount))
        assertNotSame(old, fixture.owner.model(fixture.account))
        assertEquals(2, fixture.repositories.size)
        fixture.close()
    }

    @Test fun coalescedSameAccountReturnRequiresANewGenerationAndFreshModel() = runTest {
        val fixture = WorkspaceFixture()
        fixture.owner.bindCurrentAccount()
        val oldAccount = fixture.account!!
        val old = fixture.owner.model(oldAccount)!!
        old.updateDraft("chat", "Private A")
        fixture.account = DirectChatWorkspaceAccount("B", 2)
        fixture.account = DirectChatWorkspaceAccount("A", 3)
        assertNull(fixture.owner.model(oldAccount))
        fixture.owner.bindCurrentAccount()
        val fresh = fixture.owner.model(fixture.account)!!
        assertNotSame(old, fresh)
        assertTrue(old.state.value.drafts.isEmpty())
        assertTrue(fresh.state.value.drafts.isEmpty())
        assertNull(fixture.owner.model(oldAccount))
        fixture.close()
    }

    @Test fun logoutAndActivityClearReleaseTheSingleChildObservation() = runTest {
        val fixture = WorkspaceFixture()
        fixture.owner.bindCurrentAccount()
        val account = fixture.account
        fixture.owner.model(account)
        fixture.account = null
        fixture.owner.bindCurrentAccount()
        assertNull(fixture.owner.model(account))
        assertEquals(1, fixture.repositories.single().observationStops)
        fixture.close()
        assertEquals(1, fixture.repositories.single().observationStops)
    }
}

private class WorkspaceFixture {
    var account: DirectChatWorkspaceAccount? = DirectChatWorkspaceAccount("A", 1)
    val repositories = mutableListOf<WorkspaceMemoryRepository>()
    private val rootStore = ViewModelStore()
    val owner = ViewModelProvider(rootStore, object : ViewModelProvider.Factory {
        @Suppress("UNCHECKED_CAST")
        override fun <T : ViewModel> create(modelClass: Class<T>): T =
            DirectChatWorkspaceViewModel({ account }) {
                val repository = WorkspaceMemoryRepository()
                repositories += repository
                DirectChatViewModel(repository)
            } as T
    })[DirectChatWorkspaceViewModel::class.java]
    fun close() = rootStore.clear()
}

private class WorkspaceMemoryRepository : DirectChatRepository {
    var profileCalls = 0
    var observationStops = 0
    override fun observeAccountChanges(onChange: () -> Unit): () -> Unit = { observationStops++ }
    override suspend fun profile(): ChatProfile { profileCalls++; return ChatProfile("test_22", "Test") }
    override suspend fun setup(handle: String, name: String) = Unit
    override suspend fun inbox(cursor: String?) = ChatPage<ChatSummary>(emptyList(), null)
    override suspend fun messages(id: String, cursor: String?) = ChatPage<ChatMessage>(emptyList(), null)
    override suspend fun request(handle: String) = Unit
    override suspend fun send(id: String, text: String, messageId: String) = messageId
    override suspend fun act(action: String, id: String, reason: String?) = Unit
    override fun liveInbox() = emptyFlow<Result<ChatPage<ChatSummary>>>()
    override fun liveMessages(id: String) = emptyFlow<Result<ChatPage<ChatMessage>>>()
}
