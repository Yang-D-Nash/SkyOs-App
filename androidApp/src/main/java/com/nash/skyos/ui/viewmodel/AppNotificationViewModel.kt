package com.nash.skyos.ui.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.nash.skyos.model.chat.AppNotificationItem
import com.nash.skyos.model.chat.AppNotificationRepository
import com.nash.skyos.model.chat.AppNotificationTarget
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.cancelChildren
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

data class AppNotificationState(val items: List<AppNotificationItem> = emptyList(),
    val preferences: Map<String, Boolean> = mapOf("chats" to false, "orders" to false, "support" to false),
    val busy: Boolean = false, val loaded: Boolean = false, val enabled: Boolean = false,
    val revision: Int = 0, val before: String? = null, val error: String? = null, val feedback: String? = null,
    val savedPreferences: Map<String, Boolean> = mapOf("chats" to false, "orders" to false, "support" to false)) {
    val hasUnsavedPreferences: Boolean get() = preferences != savedPreferences
}
class AppNotificationViewModel(private val repository: AppNotificationRepository) : ViewModel() {
    private val mutable = MutableStateFlow(AppNotificationState())
    val state = mutable.asStateFlow()
    fun clearPrivateState() { viewModelScope.coroutineContext.cancelChildren(); mutable.value = AppNotificationState() }
    private fun operation(body: suspend () -> Unit) {
        if (mutable.value.busy) return
        mutable.update { it.copy(busy = true, error = null, feedback = null) }
        viewModelScope.launch {
            try { body() } catch (cancel: CancellationException) { throw cancel }
            catch (error: Exception) { mutable.update { it.copy(error = error.message ?: "Momentan nicht verfügbar.") } }
            finally { mutable.update { it.copy(busy = false) } }
        }
    }
    fun load(more: Boolean = false) = operation {
        if (!more && mutable.value.hasUnsavedPreferences) {
            mutable.update { it.copy(error = "Speichere oder verwirf zuerst deine Kategorieänderungen.") }; return@operation
        }
        val page = repository.load(if (more) mutable.value.before else null)
        mutable.update { it.copy(items = if (more) (it.items + page.items).distinctBy(AppNotificationItem::id) else page.items,
            preferences = if (more) it.preferences else page.preferences, revision = if (more) it.revision else page.revision,
            savedPreferences = if (more) it.savedPreferences else page.preferences,
            enabled = page.enabled, before = page.before, loaded = true) }
    }
    fun change(key: String, enabled: Boolean) { if (!mutable.value.busy) mutable.update { it.copy(preferences = it.preferences + (key to enabled)) } }
    fun save() = operation {
        if (!mutable.value.loaded || !mutable.value.hasUnsavedPreferences) return@operation
        val revision = repository.save(mutable.value.preferences, mutable.value.revision)
        mutable.update { it.copy(revision = revision, savedPreferences = it.preferences, feedback = "Einstellungen gespeichert.") }
    }
    fun discardPreferences() { if (!mutable.value.busy) mutable.update { it.copy(preferences = it.savedPreferences, error = null, feedback = null) } }
    private suspend fun acknowledge(id: String) {
        repository.markRead(id)
        mutable.update { it.copy(items = it.items.map { item -> if (item.id == id) item.copy(read = true) else item }) }
    }
    fun markRead(id: String) = operation { acknowledge(id) }
    fun open(id: String, completed: (AppNotificationTarget) -> Unit) = operation {
        val target = repository.resolve(id)
        acknowledge(id)
        completed(target)
    }
}
