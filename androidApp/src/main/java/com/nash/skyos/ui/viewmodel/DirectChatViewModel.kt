package com.nash.skyos.ui.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.nash.skyos.model.chat.ChatMessage
import com.nash.skyos.model.chat.ChatProfile
import com.nash.skyos.model.chat.ChatSummary
import com.nash.skyos.model.chat.DirectChatRecipient
import com.nash.skyos.model.chat.DirectChatRepository
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import java.util.UUID

data class DirectChatState(
    val profile: ChatProfile? = null, val ready: Boolean = false, val busy: Boolean = false,
    val sending: Boolean = false, val error: String? = null, val live: Boolean = false,
    val liveError: String? = null, val chats: List<ChatSummary> = emptyList(),
    val messages: List<ChatMessage> = emptyList(), val selected: ChatSummary? = null,
    val inboxCursor: String? = null, val messageCursor: String? = null,
    val drafts: Map<String, String> = emptyMap(),
)

class DirectChatViewModel(private val repository: DirectChatRepository) : ViewModel() {
    private val mutable = MutableStateFlow(DirectChatState())
    val state = mutable.asStateFlow()
    private var inboxJob: Job? = null
    private var messagesJob: Job? = null
    private var connectionTimeout: Job? = null
    private var visible = false
    private var inboxRevision = 0
    private var messagesRevision = 0
    private var connectionGeneration = 0
    private var messageGeneration = 0
    private data class Pending(val chat: String, val text: String, val id: String)
    private var pending: Pending? = null

    fun updateDraft(chatId: String, text: String) {
        mutable.update { it.copy(drafts = if (text.isEmpty()) it.drafts - chatId else it.drafts + (chatId to text)) }
    }
    fun clearDraft(chatId: String, matching: String) {
        mutable.update { if (it.drafts[chatId] == matching) it.copy(drafts = it.drafts - chatId) else it }
    }

    private fun operation(body: suspend () -> Unit) {
        if (mutable.value.busy) return
        mutable.update { it.copy(busy = true, error = null) }
        viewModelScope.launch {
            try { body() }
            catch (cancel: CancellationException) { throw cancel }
            catch (error: Exception) { mutable.update { it.copy(error = error.localizedMessage ?: "Chat momentan nicht erreichbar.") } }
            finally { mutable.update { it.copy(busy = false, sending = false) } }
        }
    }
    fun load() = operation {
        val profile = repository.profile()
        mutable.update { it.copy(profile = profile) }
        if (profile != null) reloadInbox()
        mutable.update { it.copy(ready = true) }
        if (profile != null && visible) connect()
    }
    private suspend fun reloadInbox() {
        val revision = inboxRevision
        val page = repository.inbox()
        if (revision == inboxRevision) mutable.update { it.copy(chats = page.items, inboxCursor = page.cursor) }
    }
    fun setup(handle: String, name: String) = operation {
        repository.setup(handle.trim(), name.trim())
        val profile = repository.profile()
        mutable.update { it.copy(profile = profile) }
        reloadInbox(); if (visible) connect()
    }
    fun prepareRequest() { if (!mutable.value.busy) mutable.update { it.copy(error = null) } }
    fun request(handle: String, completed: () -> Unit) = operation {
        DirectChatRecipient.issue(handle, mutable.value.profile?.handle)?.let { throw IllegalArgumentException(it) }
        repository.request(DirectChatRecipient.normalized(handle)); reloadInbox(); completed()
    }
    fun moreChats() = operation {
        mutable.value.inboxCursor?.let { cursor ->
            val page = repository.inbox(cursor)
            mutable.update { it.copy(chats = (it.chats + page.items).distinctBy(ChatSummary::id), inboxCursor = page.cursor) }
        }
    }
    fun open(chat: ChatSummary) {
        if (mutable.value.busy) return
        messageGeneration++
        messagesJob?.cancel()
        mutable.update { it.copy(selected = chat, messages = emptyList(), messageCursor = null) }
        refreshMessages()
        if (visible) connect()
    }
    fun closeConversation() {
        messageGeneration++
        messagesJob?.cancel()
        mutable.update { it.copy(selected = null, messages = emptyList(), messageCursor = null) }
        if (visible) connect()
    }
    fun refreshMessages(older: Boolean = false) = operation {
        val selected = mutable.value.selected ?: return@operation
        if (selected.status != "active") return@operation
        val revision = messagesRevision
        val page = repository.messages(selected.id, if (older) mutable.value.messageCursor else null)
        if (mutable.value.selected?.id != selected.id || (!older && revision != messagesRevision)) return@operation
        mutable.update { it.copy(messages = if (older) (page.items + it.messages).distinctBy(ChatMessage::id) else page.items,
            messageCursor = page.cursor) }
    }
    fun send(text: String, completed: () -> Unit) = operation {
        val chat = mutable.value.selected ?: return@operation
        require(text.isNotBlank() && text.length <= 2000) { "Bitte 1–2000 Zeichen eingeben." }
        mutable.update { it.copy(sending = true) }
        if (pending?.chat != chat.id || pending?.text != text) pending = Pending(chat.id, text, UUID.randomUUID().toString())
        val request = pending ?: return@operation
        val confirmedId = repository.send(chat.id, text, request.id)
        val now = System.currentTimeMillis()
        mutable.update { current -> current.copy(
            messages = if (current.selected?.id == chat.id && current.messages.none { it.id == confirmedId })
                current.messages + ChatMessage(confirmedId, text, true, now) else current.messages,
            chats = current.chats.map { if (it.id == chat.id) it.copy(updatedAt = now) else it }.sortedByDescending { it.updatedAt },
        ) }
        pending = null; completed()
    }
    fun act(action: String, reason: String? = null) = operation {
        val chat = mutable.value.selected ?: return@operation
        repository.act(action, chat.id, reason); reloadInbox()
        mutable.update { current -> current.copy(selected = current.chats.firstOrNull { it.id == chat.id },
            messages = if (action == "accept") current.messages else emptyList()) }
        if (action == "accept") {
            val page = repository.messages(chat.id)
            mutable.update { it.copy(messages = page.items, messageCursor = page.cursor) }
        }
        if (visible) connect()
    }
    fun visibility(active: Boolean) { visible = active; if (active) connect() else disconnect() }
    fun disconnect() {
        connectionTimeout?.cancel(); connectionTimeout = null
        connectionGeneration++; messageGeneration++
        inboxJob?.cancel(); messagesJob?.cancel(); mutable.update { it.copy(live = false) }
    }
    fun connect() {
        disconnect()
        if (!visible || mutable.value.profile == null) return
        mutable.update { it.copy(liveError = null) }
        val generation = connectionGeneration
        connectionTimeout = viewModelScope.launch {
            delay(15000)
            if (generation == connectionGeneration && !mutable.value.live && mutable.value.liveError == null && visible) {
                inboxJob?.cancel(); messagesJob?.cancel()
                connectionGeneration++; messageGeneration++
                mutable.update { it.copy(live = false,
                    liveError = "Live-Verbindung dauert zu lange. Bitte prüfe dein Netz und verbinde erneut.") }
            }
        }
        inboxJob = viewModelScope.launch {
            repository.liveInbox().collect { result ->
                if (generation != connectionGeneration || !visible) return@collect
                result.fold(onSuccess = { page ->
                inboxRevision++
                val previousStatus = mutable.value.selected?.status
                mutable.update { current ->
                    val selected = current.selected?.let { old -> page.items.firstOrNull { it.id == old.id } ?: old }
                    current.copy(chats = page.items, inboxCursor = page.cursor, selected = selected,
                        messages = if (selected != null && selected.status != "active") emptyList() else current.messages,
                        live = if (selected == null || selected.status != "active") true else current.live)
                }
                val selected = mutable.value.selected
                if (selected?.status != "active") { messageGeneration++; messagesJob?.cancel() }
                if (selected != null && previousStatus != selected.status) connectMessages(selected)
            }, onFailure = {
                messageGeneration++
                messagesJob?.cancel()
                mutable.update { it.copy(chats = emptyList(), messages = emptyList(), live = false,
                    liveError = "Live-Verbindung unterbrochen. Bitte erneut verbinden oder aktualisieren.") }
            }) }
        }
        val selected = mutable.value.selected ?: return
        connectMessages(selected)
    }
    private fun connectMessages(selected: ChatSummary) {
        messageGeneration++
        messagesJob?.cancel()
        if (selected.status != "active") return
        val generation = messageGeneration
        messagesJob = viewModelScope.launch {
            repository.liveMessages(selected.id).collect { result ->
                if (generation != messageGeneration || !visible || mutable.value.selected?.id != selected.id) return@collect
                result.fold(onSuccess = { page ->
                messagesRevision++
                mutable.update { current ->
                    if (current.selected?.id != selected.id) current else {
                        val ids = page.items.map(ChatMessage::id).toSet()
                        val oldest = page.items.firstOrNull()?.sentAt
                        val older = current.messages.filter { it.id !in ids && oldest != null && it.sentAt < oldest }
                        current.copy(messages = older + page.items, messageCursor = if (older.isEmpty()) page.cursor else current.messageCursor,
                            live = true, liveError = null)
                    }
                }
            }, onFailure = { mutable.update { it.copy(messages = emptyList(), live = false,
                liveError = "Nachrichten sind live nicht erreichbar. Bitte erneut verbinden.") } }) }
        }
    }
}
