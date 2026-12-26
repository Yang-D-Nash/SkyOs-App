package com.nash.skyos.ui.viewmodel

import androidx.lifecycle.ViewModel
import com.nash.skyos.R
import com.nash.skyos.data.AppTextResolver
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
    val readWarning: String? = null,
    val savedPreferences: Map<String, Boolean> = mapOf("chats" to false, "orders" to false, "support" to false)) {
    val hasUnsavedPreferences: Boolean get() = preferences != savedPreferences
}
class AppNotificationViewModel(private val repository: AppNotificationRepository,
    private val accountIsCurrent: () -> Boolean = { true }) : ViewModel() {
    private val mutable = MutableStateFlow(AppNotificationState())
    val state = mutable.asStateFlow()
    private var generation = 0L
    private var active = true
    private var pendingTarget: Pair<Long, AppNotificationTarget>? = null
    fun clearPrivateState() {
        generation++; active = false; pendingTarget = null
        viewModelScope.coroutineContext.cancelChildren(); mutable.value = AppNotificationState()
    }
    fun beginPresentation() { if (!active) { generation++; active = true } }
    private fun isCurrent(token: Long) = active && generation == token && accountIsCurrent()
    private fun operation(body: suspend (Long) -> Unit) {
        if (!active || mutable.value.busy || !accountIsCurrent()) return
        val token = generation
        pendingTarget = null
        mutable.update { it.copy(busy = true, error = null, feedback = null, readWarning = null) }
        viewModelScope.launch {
            try { if (isCurrent(token)) body(token) } catch (cancel: CancellationException) { throw cancel }
            catch (error: Exception) { if (isCurrent(token)) mutable.update { it.copy(error = AppTextResolver.string(R.string.notifications_ui_error)) } }
            finally { if (isCurrent(token)) mutable.update { it.copy(busy = false) } }
        }
    }
    fun load(more: Boolean = false) = operation { token ->
        if (!more && mutable.value.hasUnsavedPreferences) {
            mutable.update { it.copy(error = AppTextResolver.string(R.string.notifications_status_unsaved_error)) }; return@operation
        }
        if (more && mutable.value.before == null) return@operation
        val page = repository.load(if (more) mutable.value.before else null)
        if (!isCurrent(token)) return@operation
        mutable.update { it.copy(items = if (more) (it.items + page.items).distinctBy(AppNotificationItem::id) else page.items,
            preferences = if (more) it.preferences else page.preferences, revision = if (more) it.revision else page.revision,
            savedPreferences = if (more) it.savedPreferences else page.preferences,
            enabled = page.enabled, before = page.before, loaded = true) }
    }
    fun change(key: String, enabled: Boolean) { if (active && !mutable.value.busy && accountIsCurrent()) mutable.update { it.copy(preferences = it.preferences + (key to enabled)) } }
    fun save() = operation { token ->
        if (!mutable.value.loaded || !mutable.value.hasUnsavedPreferences) return@operation
        val submitted = mutable.value.preferences.toMap()
        val revision = repository.save(submitted, mutable.value.revision)
        if (!isCurrent(token)) return@operation
        mutable.update { it.copy(revision = revision, savedPreferences = submitted, feedback = AppTextResolver.string(R.string.notifications_status_saved)) }
    }
    fun discardPreferences() { if (!mutable.value.busy) mutable.update { it.copy(preferences = it.savedPreferences, error = null, feedback = null) } }
    private suspend fun acknowledge(id: String, token: Long) {
        repository.markRead(id)
        if (!isCurrent(token)) return
        mutable.update { it.copy(items = it.items.map { item -> if (item.id == id) item.copy(read = true) else item }) }
    }
    fun markRead(id: String) = operation { token -> acknowledge(id, token) }
    fun open(id: String, completed: (AppNotificationTarget) -> Unit) = operation { token ->
        val target = repository.resolve(id)
        if (!isCurrent(token)) return@operation
        try {
            acknowledge(id, token)
        } catch (cancel: CancellationException) { throw cancel }
        catch (error: Exception) {
            if (!isCurrent(token)) return@operation
            pendingTarget = token to target
            mutable.update { it.copy(readWarning = AppTextResolver.string(R.string.notifications_ui_read_warning)) }
            return@operation
        }
        if (isCurrent(token)) completed(target)
    }
    fun takePendingTarget(): AppNotificationTarget? {
        val pending = pendingTarget
        cancelPendingTarget()
        return pending?.takeIf { isCurrent(it.first) }?.second
    }
    fun cancelPendingTarget() { pendingTarget = null; mutable.update { it.copy(readWarning = null) } }
}
