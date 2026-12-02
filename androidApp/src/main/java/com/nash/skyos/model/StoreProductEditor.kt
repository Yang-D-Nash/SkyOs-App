package com.nash.skyos.model

import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow

data class StoreProductEditorState(val draft: StoreProductConfiguration = StoreProductConfiguration(),
    val loaded: StoreProductConfigurationSnapshot? = null, val busy: Boolean = false, val message: String? = null, val invalidated: Boolean = false) {
    val dirty get() = loaded?.let { draft != it.draft } == true
    val canSave get() = !invalidated && !busy && dirty && draft.issue == null && loaded != null
}
/** Owner-scoped orchestration; injected memory transport works without SDK initialization. */
class StoreProductEditor(private val service: StoreProductConfigurationServing, private val isCurrent: () -> Boolean) {
    private val mutable = MutableStateFlow(StoreProductEditorState())
    val state = mutable.asStateFlow()
    private var generation = 0
    fun invalidate() { generation++; mutable.value = StoreProductEditorState(invalidated = true, message = "Owner-Sitzung geändert. Verwaltung neu öffnen.") }
    private fun current(): Boolean {
        if (mutable.value.invalidated || !isCurrent()) {
            invalidate()
            return false
        }
        return true
    }
    fun edit(draft: StoreProductConfiguration) { if (current() && !mutable.value.busy) mutable.value = mutable.value.copy(draft = draft, message = null) }
    suspend fun load(discard: Boolean = false) {
        currentCoroutineContext().ensureActive()
        if (!current() || mutable.value.busy || (mutable.value.dirty && !discard)) return
        val attempt = ++generation; mutable.value = mutable.value.copy(busy = true, message = null)
        try {
            val value = service.load()
            currentCoroutineContext().ensureActive()
            if (current() && attempt == generation) mutable.value = StoreProductEditorState(draft = value.draft, loaded = value)
        } catch (error: Exception) {
            if (current() && attempt == generation) mutable.value = mutable.value.copy(message = error.message)
            if (error is CancellationException) throw error
        } finally { if (attempt == generation) mutable.value = mutable.value.copy(busy = false) }
    }
    suspend fun save() {
        currentCoroutineContext().ensureActive()
        if (!current() || !mutable.value.canSave) return
        val snapshot = requireNotNull(mutable.value.loaded); val submitted = mutable.value.draft.normalized()
        val attempt = ++generation; mutable.value = mutable.value.copy(busy = true, message = null)
        try {
            service.save(submitted, snapshot.token)
            currentCoroutineContext().ensureActive()
            if (current() && attempt == generation) mutable.value = StoreProductEditorState(draft = submitted,
                message = "Konfiguration gespeichert. Serverstand neu laden, bevor du weiter bearbeitest. Keine Produkte oder Preise im Store angelegt.")
        } catch (error: Exception) {
            if (current() && attempt == generation) mutable.value = mutable.value.copy(message = "Speichern nicht bestätigt. Entwurf bleibt erhalten. Serverstand vor Wiederholung prüfen. ${error.message.orEmpty()}")
            if (error is CancellationException) throw error
        } finally { if (attempt == generation) mutable.value = mutable.value.copy(busy = false) }
    }
}
