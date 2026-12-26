package com.nash.skyos.ui.viewmodel

import androidx.lifecycle.ViewModel
import com.nash.skyos.data.repository.chatFailureMessage
import com.nash.skyos.R
import com.nash.skyos.data.AppTextResolver
import androidx.lifecycle.viewModelScope
import com.nash.skyos.model.chat.ChatMessage
import com.nash.skyos.model.chat.ChatSummary
import com.nash.skyos.model.chat.DirectChatRecipient
import com.nash.skyos.model.chat.DirectChatRepository
import com.nash.skyos.model.chat.DirectChatSendAttempt
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

class DirectChatViewModel(repository: DirectChatRepository) : ViewModel() {
    private val repository = com.nash.skyos.model.chat.SessionBoundDirectChatRepository(repository)
    private val mutable = MutableStateFlow(DirectChatState())
    val state = mutable.asStateFlow()
    private var inboxJob: Job? = null
    private var messagesJob: Job? = null
    private var connectionTimeout: Job? = null
    private var visible = false
    private val visibilityOwners = mutableSetOf<Any>()
    private var inboxRevision = 0
    private var messagesRevision = 0
    private var connectionGeneration = 0
    private var liveScope: Pair<String?, String?>? = null
    private var messageGeneration = 0
    private val pending = mutableMapOf<String, DirectChatSendAttempt>()
    private var operationGeneration = 0
    private var operationJob: Job? = null
    private val stopAccountObservation = this.repository.observeAccountChanges { clearPrivateState() }

    fun clearPrivateState() {
        operationGeneration++
        operationJob?.cancel(); operationJob = null
        disconnect()
        pending.clear()
        mutable.value = DirectChatState(sessionRevision = mutable.value.sessionRevision + 1)
    }

    override fun onCleared() {
        stopAccountObservation()
        visibilityOwners.clear()
        clearPrivateState()
        super.onCleared()
    }

    fun updateDraft(chatId: String, text: String) {
        mutable.update { it.copy(drafts = if (text.isEmpty()) it.drafts - chatId else it.drafts + (chatId to text)) }
    }
    private fun operation(body: suspend () -> Unit) {
        if (mutable.value.busy) return
        mutable.update { it.copy(busy = true, error = null) }
        val generation = operationGeneration
        operationJob = viewModelScope.launch {
            try { body() }
            catch (cancel: CancellationException) { throw cancel }
            catch (error: Exception) { if (generation == operationGeneration) mutable.update { it.copy(error = chatFailureMessage(error)) } }
            finally { if (generation == operationGeneration) mutable.update { it.copy(busy = false, sending = false, sendingChatId = null) } }
        }
    }
    fun loadIfNeeded() {
        if (!mutable.value.ready) load() else if (visible) connect()
    }
    fun load() {
        // A remembered own profile opens Chats at once; the server check follows without
        // blocking taps, sends or new requests.
        val cached = repository.cachedProfile()
        if (mutable.value.profile == null && cached != null && !cached.disabled) {
            mutable.update { it.copy(profile = cached, ready = true, error = null) }
            if (visible) connect()
            confirmProfile()
            return
        }
        loadFromServer()
    }
    private fun confirmProfile() {
        val generation = operationGeneration
        viewModelScope.launch {
            val profile = try { repository.profile() }
                catch (cancel: CancellationException) { throw cancel }
                catch (_: Exception) { return@launch }
            if (generation != operationGeneration) return@launch
            repository.rememberProfile(profile)
            mutable.update { it.copy(profile = profile) }
            if (profile == null || profile.disabled) {
                disconnect()
                mutable.update { it.copy(chats = emptyList(), messages = emptyList(), selected = null,
                    inboxCursor = null, messageCursor = null, inboxLoaded = false) }
            }
        }
    }
    private fun loadFromServer() = operation {
        // Inbox listener runs alongside the profile call (rules authorize it); an early denial stays silent.
        if (visible && mutable.value.profile == null) connect(early = true)
        val profile = repository.profile()
        repository.rememberProfile(profile)
        // The authorized realtime page is the initial list; avoid a duplicate callable read.
        mutable.update { it.copy(profile = profile, ready = true) }
        if (profile == null || profile.disabled) {
            disconnect()
            mutable.update { it.copy(chats = emptyList(), messages = emptyList(), selected = null,
                inboxCursor = null, messageCursor = null, inboxLoaded = false) }
        }
        if (profile != null && visible) connect()
    }
    private suspend fun reloadInbox() {
        val revision = inboxRevision
        val page = repository.inbox()
        if (revision == inboxRevision) mutable.update { it.copy(chats = page.items, inboxCursor = page.cursor,
            inboxLoaded = true, inboxLoading = false) }
    }
    fun refreshInbox() = operation { if (mutable.value.ready && mutable.value.profile != null && mutable.value.profile?.disabled != true) reloadInbox() }
    fun setup(handle: String, name: String) = operation {
        repository.setup(handle.trim(), name.trim())
        val profile = repository.profile()
        repository.rememberProfile(profile)
        mutable.update { it.copy(profile = profile, ready = true) }
        if (visible) connect()
    }
    fun prepareRequest() { if (!mutable.value.busy) mutable.update { it.copy(error = null) } }
    fun request(handle: String, completed: () -> Unit) = operation {
        DirectChatRecipient.issue(handle, mutable.value.profile?.handle)?.let { issue -> mutable.update { it.copy(error = issue) }; return@operation }
        repository.request(DirectChatRecipient.normalized(handle))
        // Clear only after the write acknowledgement, independently of list refresh.
        completed()
        try { reloadInbox() }
        catch (error: CancellationException) { throw error }
        catch (_: Exception) {
            mutable.update { it.copy(error = "Anfrage gesendet. Die Chatliste konnte noch nicht aktualisiert werden. Bitte aktualisiere die Liste.") }
        }
    }
    fun moreChats() = operation {
        mutable.value.inboxCursor?.let { cursor ->
            val page = repository.inbox(cursor)
            mutable.update { it.copy(chats = (it.chats + page.items).distinctBy(ChatSummary::id), inboxCursor = page.cursor) }
        }
    }
    fun open(chat: ChatSummary) {
        // Selecting a conversation is local; a running profile check or send must not swallow the tap.
        if (mutable.value.selected?.id == chat.id && mutable.value.selected?.status == chat.status) {
            if (visible) connect()
            return
        }
        messageGeneration++
        messagesJob?.cancel()
        mutable.update { it.copy(selected = chat, messages = emptyList(), messageCursor = null) }
        // The realtime first page already includes the initial messages and older-page cursor.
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
        reconcileDelivery(selected.id, page.items)
    }
    fun send(text: String, expectedChatId: String? = mutable.value.selected?.id, completed: () -> Unit = {}) = operation {
        val chat = mutable.value.selected?.takeIf { it.id == expectedChatId } ?: return@operation
        if (chat.status != "active" || pending[chat.id]?.let { it.text != text } == true) return@operation
        require(DirectChatSendAttempt.canSend(text)) {
            com.nash.skyos.data.AppTextResolver.string(com.nash.skyos.R.string.chat_composer_invalid_message)
        }
        val generation = operationGeneration
        val request = pending.getOrPut(chat.id) { DirectChatSendAttempt(text) }
        mutable.update { it.copy(sending = true, sendingChatId = chat.id, unconfirmedTexts = it.unconfirmedTexts + (chat.id to text)) }
        val confirmedId = try { repository.send(chat.id, text, request.id) }
            catch (cancel: CancellationException) { throw cancel }
            catch (_: Exception) { return@operation } // Composer reports the unconfirmed delivery for this chat only.
        if (generation != operationGeneration) return@operation
        mutable.update { current ->
            val (messages, chats) = request.projection(chat.id, confirmedId, current.selected?.id,
                current.messages, current.chats, System.currentTimeMillis())
            current.copy(messages = messages, chats = chats)
        }
        confirmSend(chat.id, request); completed()
    }

    private fun confirmSend(chatId: String, request: DirectChatSendAttempt) {
        if (pending[chatId]?.id != request.id) return
        pending.remove(chatId)
        mutable.update { current ->
            current.copy(unconfirmedTexts = current.unconfirmedTexts - chatId,
                drafts = if (current.drafts[chatId] == request.text) current.drafts - chatId else current.drafts)
        }
    }

    private fun reconcileDelivery(chatId: String, messages: List<ChatMessage>) {
        val request = pending[chatId] ?: return
        if (request.isConfirmed(messages)) confirmSend(chatId, request)
    }
    fun act(action: String, reason: String? = null) = operation {
        val chat = mutable.value.selected ?: return@operation
        repository.act(action, chat.id, reason); reloadInbox()
        mutable.update { current -> current.copy(selected = current.chats.firstOrNull { it.id == chat.id },
            messages = if (action == "accept") current.messages else emptyList()) }
        if (visible) connect()
    }
    fun visibility(active: Boolean, owner: Any = this) {
        if (active) visibilityOwners.add(owner) else visibilityOwners.remove(owner)
        visible = visibilityOwners.isNotEmpty()
        if (visible) connect() else disconnect()
    }
    fun disconnect() {
        liveScope = null
        connectionTimeout?.cancel(); connectionTimeout = null
        connectionGeneration++; messageGeneration++
        inboxJob?.cancel(); messagesJob?.cancel(); mutable.update { it.copy(live = false, inboxLoading = false) }
    }
    fun connect(early: Boolean = false) {
        if (!visible || (mutable.value.profile == null && !(early && mutable.value.selected == null)) ||
            mutable.value.profile?.disabled == true) { disconnect(); return }
        val scope = mutable.value.selected?.id to mutable.value.selected?.status
        if (liveScope == scope) return
        disconnect()
        liveScope = scope
        mutable.update { it.copy(liveError = null, inboxLoading = !it.inboxLoaded) }
        val generation = connectionGeneration
        connectionTimeout = viewModelScope.launch {
            delay(15000)
            if (generation == connectionGeneration && (!mutable.value.live || !mutable.value.inboxLoaded) && mutable.value.liveError == null && visible) {
                inboxJob?.cancel(); messagesJob?.cancel()
                liveScope = null
                connectionGeneration++; messageGeneration++
                mutable.update { it.copy(live = false, inboxLoading = false,
                    liveError = if (mutable.value.ready) AppTextResolver.string(R.string.chat_external_connected_late) else null) }
            }
        }
        inboxJob = viewModelScope.launch {
            repository.liveInbox().collect { result ->
                if (generation != connectionGeneration || !visible) return@collect
                result.fold(onSuccess = { page ->
                // Cached rows show at once but never count as a confirmed live connection.
                if (page.cached) { mutable.update { it.copy(chats = page.items, inboxCursor = page.cursor, inboxLoaded = true) }; return@fold }
                inboxRevision++
                val previousStatus = mutable.value.selected?.status
                mutable.update { current ->
                    val selected = current.selected?.let { old -> page.items.firstOrNull { it.id == old.id } ?: old }
                    current.copy(chats = page.items, inboxCursor = page.cursor, selected = selected,
                        inboxLoaded = true, inboxLoading = false,
                        messages = if (selected != null && selected.status != "active") emptyList() else current.messages,
                        live = if (selected == null || selected.status != "active") true else current.live)
                }
                val selected = mutable.value.selected
                if (selected?.status != "active") { messageGeneration++; messagesJob?.cancel() }
                if (selected != null && previousStatus != selected.status) connectMessages(selected)
            }, onFailure = {
                disconnect()
                mutable.update { it.copy(chats = emptyList(), messages = emptyList(), live = false, inboxLoaded = false,
                    liveError = if (mutable.value.ready) AppTextResolver.string(R.string.chat_external_disconnected) else null) }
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
                if (page.cached && mutable.value.messages.isNotEmpty()) return@fold
                messagesRevision++
                mutable.update { current ->
                    if (current.selected?.id != selected.id) current else {
                        val ids = page.items.map(ChatMessage::id).toSet()
                        val oldest = page.items.firstOrNull()?.sentAt
                        val older = current.messages.filter { it.id !in ids && oldest != null && it.sentAt < oldest }
                        current.copy(messages = older + page.items, messageCursor = if (older.isEmpty()) page.cursor else current.messageCursor,
                            live = current.live || !page.cached, liveError = if (page.cached) current.liveError else null)
                    }
                }
                if (!page.cached) reconcileDelivery(selected.id, page.items)
            }, onFailure = { disconnect(); mutable.update { it.copy(messages = emptyList(), live = false,
                liveError = AppTextResolver.string(R.string.chat_external_transcript)) } }) }
        }
    }
}
