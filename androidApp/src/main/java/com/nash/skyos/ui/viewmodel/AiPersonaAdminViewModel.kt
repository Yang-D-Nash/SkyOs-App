package com.nash.skyos.ui.viewmodel

import android.content.ContentResolver
import android.net.Uri
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.nash.skyos.data.AiPersonaAction
import com.nash.skyos.data.AiPersonaClient
import com.nash.skyos.data.AiPersonaException
import com.nash.skyos.data.AiPersonaImagePreparer
import com.nash.skyos.data.AiPersonaRecord
import com.nash.skyos.data.AiPersonaReferenceSlot
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

data class AiPersonaAdminState(
    val records: List<AiPersonaRecord> = emptyList(),
    val isLoading: Boolean = false,
    val isSaving: Boolean = false,
    val errorMessage: String? = null,
    val showsArchived: Boolean = false,
) {
    val visibleRecords: List<AiPersonaRecord> get() = records.filter { showsArchived || !it.archived }
    fun record(id: String?): AiPersonaRecord? = records.firstOrNull { it.id == id }
}

/**
 * Owner-Verwaltung der Personen für die Bild-KI. Jede Änderung trägt den gesehenen Stand (Revision);
 * hat sich der Eintrag inzwischen geändert, lädt die Liste neu statt zu überschreiben.
 */
class AiPersonaAdminViewModel(
    private val client: AiPersonaClient = AiPersonaClient(),
) : ViewModel() {
    private val _state = MutableStateFlow(AiPersonaAdminState())
    val state: StateFlow<AiPersonaAdminState> = _state.asStateFlow()
    private var loadJob: Job? = null

    fun reload() {
        loadJob?.cancel()
        _state.update { it.copy(isLoading = true) }
        loadJob = viewModelScope.launch {
            try {
                val records = client.manage(AiPersonaAction.Load)
                _state.update { it.copy(records = records, isLoading = false, errorMessage = null) }
            } catch (error: Throwable) {
                if (error is CancellationException) throw error
                _state.update { it.copy(isLoading = false, errorMessage = error.message) }
            }
        }
    }

    fun toggleArchived(show: Boolean) = _state.update { it.copy(showsArchived = show) }

    fun perform(action: AiPersonaAction, onSuccess: () -> Unit = {}) {
        if (_state.value.isSaving) return
        loadJob?.cancel()  // eine laufende Liste darf das Ergebnis nicht überschreiben
        _state.update { it.copy(isSaving = true) }
        viewModelScope.launch {
            try {
                val records = client.manage(action)
                _state.update { it.copy(records = records, isSaving = false, errorMessage = null) }
                onSuccess()
            } catch (error: Throwable) {
                if (error is CancellationException) throw error
                _state.update { it.copy(isSaving = false, errorMessage = error.message) }
                if ((error as? AiPersonaException)?.reason == "persona_conflict") reload()
            }
        }
    }

    fun upload(contentResolver: ContentResolver, uri: Uri, record: AiPersonaRecord, slot: AiPersonaReferenceSlot) {
        viewModelScope.launch {
            val prepared = withContext(Dispatchers.Default) { AiPersonaImagePreparer.prepare(contentResolver, uri) }
            if (prepared == null) {
                _state.update { it.copy(errorMessage = AiPersonaException("persona_image_invalid").message) }
                return@launch
            }
            perform(AiPersonaAction.UploadReference(record.id, record.revision, slot, prepared.reference, prepared.preview))
        }
    }

    fun clearError() = _state.update { it.copy(errorMessage = null) }
}
