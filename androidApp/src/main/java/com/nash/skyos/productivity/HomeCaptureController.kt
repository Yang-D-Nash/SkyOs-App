package com.nash.skyos.productivity

import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow

/** SDK-free state; callers serialize access on the Home ViewModel's main dispatcher. */
class HomeCaptureController(
    private val currentSession: () -> ReminderCreationSession?,
    private val write: suspend (HomeCaptureRequest) -> Unit,
) {
    private val mutableState = MutableStateFlow(HomeCaptureState())
    val state = mutableState.asStateFlow()
    private var pending: HomeCaptureRequest? = null
    private var generation = 0L

    fun sessionChanged() {
        if (pending?.session == currentSession() && pending != null) return
        generation++
        pending = null
        mutableState.value = HomeCaptureState()
    }

    suspend fun create(expected: ReminderCreationSession?, collection: String, title: String,
                       content: String, dueMillis: Long?): Boolean {
        if (mutableState.value.saving) return false
        if (expected == null) {
            if (currentSession() == null) mutableState.value = HomeCaptureState(failed = true, collection = collection)
            return false
        }
        if (expected != currentSession()) return false
        if (collection !in listOf("tasks", "notes") || title.isBlank()) {
            mutableState.value = HomeCaptureState(failed = true, collection = collection)
            return false
        }
        val request = pending?.takeIf { it.session == expected && it.collection == collection &&
            it.title == title && it.content == content && it.dueMillis == dueMillis }
            ?: HomeCaptureRequest(expected, collection, title, content, dueMillis)
        pending = request
        val revision = generation
        fun current() = generation == revision && currentSession() == expected && pending === request
        mutableState.value = HomeCaptureState(saving = true, collection = collection)
        return try {
            write(request)
            if (current()) {
                pending = null
                mutableState.value = HomeCaptureState()
                true
            } else false
        } catch (cancelled: CancellationException) {
            if (current()) mutableState.value = HomeCaptureState(failed = true, collection = collection)
            throw cancelled
        } catch (_: Exception) {
            if (current()) mutableState.value = HomeCaptureState(failed = true, collection = collection)
            false
        } finally {
            if (generation == revision && currentSession() != expected && pending === request) sessionChanged()
        }
    }
}
