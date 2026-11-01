package com.nash.skyos.productivity

import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import java.util.UUID

data class ReminderCreationSession(val uid: String, val epoch: Long)
data class ReminderSubmission(val session: ReminderCreationSession, val id: String, val title: String,
    val dueMillis: Long, val timezone: String)
enum class ReminderCreationError { InvalidInput, NotConfirmed }
data class ReminderCreationState(val saving: Boolean = false, val error: ReminderCreationError? = null)

/** SDK-free, sheet-independent state. Identical retries keep their document ID within this session. */
class ReminderCreationController(private val session: () -> ReminderCreationSession?,
    private val write: suspend (ReminderSubmission) -> Unit,
    private val afterStored: (ReminderSubmission) -> Unit = {},
    private val clock: () -> Long = System::currentTimeMillis,
    private val newID: () -> String = { UUID.randomUUID().toString() }) {
    private val mutable = MutableStateFlow(ReminderCreationState())
    val state = mutable.asStateFlow()
    private var generation = 0L
    private var pending: ReminderSubmission? = null

    fun reset() { generation++; pending = null; mutable.value = ReminderCreationState() }

    suspend fun create(expected: ReminderCreationSession?, title: String, dueMillis: Long, timezone: String): Boolean {
        if (mutable.value.saving) return false
        if (expected == null || session() != expected) return false
        if (title.isBlank() || title.trim().length > 180 || dueMillis <= clock()) {
            mutable.value = ReminderCreationState(error = ReminderCreationError.InvalidInput)
            return false
        }
        val normalized = title.trim()
        val request = pending?.takeIf { it.session == expected && it.title == normalized &&
            it.dueMillis == dueMillis && it.timezone == timezone }
            ?: ReminderSubmission(expected, newID(), normalized, dueMillis, timezone)
        pending = request
        val identity = generation
        fun current() = identity == generation && session() == expected
        mutable.value = ReminderCreationState(saving = true)
        try {
            write(request)
            if (!current()) return false
            // A local notification failure must not turn an acknowledged write into a failed creation.
            runCatching { afterStored(request) }
            if (!current()) return false
            pending = null
            return true
        } catch (cancel: CancellationException) {
            throw cancel
        } catch (_: Exception) {
            if (current()) mutable.value = ReminderCreationState(error = ReminderCreationError.NotConfirmed)
            return false
        } finally {
            if (current()) mutable.value = mutable.value.copy(saving = false)
        }
    }
}
