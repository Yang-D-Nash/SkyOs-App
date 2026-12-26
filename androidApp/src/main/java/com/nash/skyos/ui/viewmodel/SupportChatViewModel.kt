package com.nash.skyos.ui.viewmodel

import androidx.lifecycle.ViewModel
import com.nash.skyos.data.repository.chatFailureMessage
import androidx.lifecycle.viewModelScope
import com.nash.skyos.R
import com.nash.skyos.data.AppTextResolver
import com.nash.skyos.model.chat.ChatMessage
import com.nash.skyos.model.chat.SupportChatRepository
import com.nash.skyos.model.chat.SupportTicket
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Job
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import java.util.UUID

data class SupportChatState(val items: List<SupportTicket> = emptyList(), val selected: SupportTicket? = null,
    val messages: List<ChatMessage> = emptyList(), val cursor: Long? = null, val canSend: Boolean = false,
    val status: String = "", val busy: Boolean = false, val loaded: Boolean = false, val error: String? = null,
    val accountRevision: Long = 0, val sending: Boolean = false)

class SupportChatViewModel(repository: SupportChatRepository, private val mode: String) : ViewModel() {
    private val repository = com.nash.skyos.model.chat.SessionBoundSupportRepository(repository)
    private val mutable = MutableStateFlow(SupportChatState())
    val state = mutable.asStateFlow()
    private data class PendingCreate(val title: String, val body: String, val live: Boolean, val id: String)
    private var pendingCreate: PendingCreate? = null
    private var pendingSend: Triple<String, String, String>? = null
    private var generation = 0L
    private var work: Job? = null
    private val stopAccountObservation = this.repository.observeAccountChanges { clearPrivateState() }
    fun clearPrivateState() {
        generation++; work?.cancel(); work = null
        pendingCreate = null; pendingSend = null
        mutable.value = SupportChatState(accountRevision = mutable.value.accountRevision + 1)
    }
    override fun onCleared() { stopAccountObservation(); clearPrivateState(); super.onCleared() }
    private fun operation(sending: Boolean = false, body: suspend () -> Unit) {
        if (mutable.value.busy) return
        mutable.update { it.copy(busy = true, sending = sending, error = null) }
        val identity = generation
        work = viewModelScope.launch {
            try { body() } catch (cancel: CancellationException) { throw cancel }
            catch (error: Exception) { if (identity == generation) mutable.update { it.copy(error = chatFailureMessage(error)) } }
            finally { if (identity == generation) mutable.update { it.copy(busy = false, sending = false) } }
        }
    }
    fun load() = operation { refreshList() }
    private suspend fun refreshList() {
        val items = repository.list(mode)
        mutable.update { it.copy(items = items, loaded = true) }
    }
    fun create(title: String, body: String, live: Boolean, completed: () -> Unit) = operation {
        require(title.isNotBlank() && title.length <= 120 && body.isNotBlank() && body.length <= 2000)
        if (pendingCreate?.let { it.title == title && it.body == body && it.live == live } != true)
            pendingCreate = PendingCreate(title, body, live, UUID.randomUUID().toString())
        val pending = requireNotNull(pendingCreate)
        repository.create(pending.id, title, body, live)
        // Write acknowledgement is independent of the following list refresh.
        pendingCreate = null; completed()
        try { refreshList() }
        catch (cancel: CancellationException) { throw cancel }
        catch (_: Exception) {
            mutable.update { it.copy(error = AppTextResolver.string(R.string.support_experience_request_sent)) }
        }
    }
    fun change(action: String, ticket: SupportTicket, target: String? = null) = operation {
        repository.change(action, ticket, target); refreshList()
    }
    fun open(ticket: SupportTicket) {
        if (mutable.value.busy) return
        mutable.update { it.copy(selected = ticket, messages = emptyList(), cursor = null, canSend = false, status = ticket.status) }
        messages()
    }
    fun back() { mutable.update { it.copy(selected = null, messages = emptyList(), cursor = null, canSend = false) } }
    fun messages(older: Boolean = false) = operation {
        val id = mutable.value.selected?.id ?: return@operation
        if (older && mutable.value.cursor == null) return@operation
        val identity = generation
        try {
            val page = repository.messages(id, if (older) mutable.value.cursor else null)
            if (identity != generation || mutable.value.selected?.id != id) return@operation
            mutable.update { it.copy(messages = if (older) (page.messages + it.messages).distinctBy(ChatMessage::id) else page.messages,
                cursor = page.cursor, status = page.status, canSend = page.canSend) }
        } catch (error: Exception) {
            invalidateTranscript(identity, id)
            throw error // Preserve cancellation and the existing operation error boundary.
        }
    }
    private fun invalidateTranscript(identity: Long, id: String) {
        if (identity == generation && mutable.value.selected?.id == id) {
            mutable.update { it.copy(messages = emptyList(), cursor = null, canSend = false) }
        }
    }
    fun send(text: String, completed: () -> Unit) = operation(sending = true) {
        val id = mutable.value.selected?.id ?: return@operation
        require(text.isNotBlank() && text.length <= 2000 && mutable.value.canSend)
        if (pendingSend?.first != id || pendingSend?.second != text) pendingSend = Triple(id, text, UUID.randomUUID().toString())
        val pending = requireNotNull(pendingSend)
        val identity = generation
        try { repository.send(id, pending.third, text) }
        catch (error: Exception) {
            invalidateTranscript(identity, id)
            throw error // Keep pendingSend for an explicit idempotent retry after reloading access.
        }
        if (identity != generation || mutable.value.selected?.id != id) return@operation
        if (mutable.value.selected?.id == id) mutable.update { current ->
            current.copy(messages = (current.messages + ChatMessage(pending.third, text, true, System.currentTimeMillis())).distinctBy(ChatMessage::id))
        }
        pendingSend = null; completed()
    }
}
