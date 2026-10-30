package com.nash.skyos.ui.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.nash.skyos.model.chat.ChatMessage
import com.nash.skyos.model.chat.SupportChatRepository
import com.nash.skyos.model.chat.SupportTicket
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import java.util.UUID

data class SupportChatState(val items: List<SupportTicket> = emptyList(), val selected: SupportTicket? = null,
    val messages: List<ChatMessage> = emptyList(), val cursor: Long? = null, val canSend: Boolean = false,
    val status: String = "", val busy: Boolean = false, val loaded: Boolean = false, val error: String? = null)

class SupportChatViewModel(private val repository: SupportChatRepository, private val mode: String) : ViewModel() {
    private val mutable = MutableStateFlow(SupportChatState())
    val state = mutable.asStateFlow()
    private data class PendingCreate(val title: String, val body: String, val live: Boolean, val id: String)
    private var pendingCreate: PendingCreate? = null
    private var pendingSend: Triple<String, String, String>? = null
    private fun operation(body: suspend () -> Unit) {
        if (mutable.value.busy) return
        mutable.update { it.copy(busy = true, error = null) }
        viewModelScope.launch {
            try { body() } catch (cancel: CancellationException) { throw cancel }
            catch (error: Exception) { mutable.update { it.copy(error = error.localizedMessage ?: "Support momentan nicht erreichbar.") } }
            finally { mutable.update { it.copy(busy = false) } }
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
        refreshList(); pendingCreate = null; completed()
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
        val page = repository.messages(id, if (older) mutable.value.cursor else null)
        if (mutable.value.selected?.id != id) return@operation
        mutable.update { it.copy(messages = if (older) (page.messages + it.messages).distinctBy(ChatMessage::id) else page.messages,
            cursor = page.cursor, status = page.status, canSend = page.canSend) }
    }
    fun send(text: String, completed: () -> Unit) = operation {
        val id = mutable.value.selected?.id ?: return@operation
        require(text.isNotBlank() && text.length <= 2000 && mutable.value.canSend)
        if (pendingSend?.first != id || pendingSend?.second != text) pendingSend = Triple(id, text, UUID.randomUUID().toString())
        val pending = requireNotNull(pendingSend)
        repository.send(id, pending.third, text)
        if (mutable.value.selected?.id == id) mutable.update { current ->
            current.copy(messages = (current.messages + ChatMessage(pending.third, text, true, System.currentTimeMillis())).distinctBy(ChatMessage::id))
        }
        pendingSend = null; completed()
    }
}
