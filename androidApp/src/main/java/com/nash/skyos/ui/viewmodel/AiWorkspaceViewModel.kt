package com.nash.skyos.ui.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.nash.skyos.data.AiWorkspaceAssignment
import com.nash.skyos.data.AiWorkspaceAssistant
import com.nash.skyos.data.AiWorkspaceClient
import com.nash.skyos.data.AiWorkspaceProject
import com.nash.skyos.data.AiWorkspaceSelection
import com.nash.skyos.data.AiWorkspaceSnapshot
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

data class AiWorkspaceUiState(
    val snapshot: AiWorkspaceSnapshot = AiWorkspaceSnapshot(),
    val isLoading: Boolean = false,
    val isSaving: Boolean = false,
    val errorMessage: String? = null,
    /** Filter der Chatliste in der Seitenleiste (null = alle Chats). */
    val selectedProjectId: String? = null,
) {
    val canCreateProject: Boolean get() = snapshot.limits.projects?.let { snapshot.projects.size < it } ?: true
    val canCreateAssistant: Boolean get() = snapshot.limits.assistants?.let { snapshot.assistants.size < it } ?: true

    fun assignment(sessionId: String?): AiWorkspaceAssignment? = sessionId?.let { snapshot.assignments[it.uppercase()] }
    fun project(sessionId: String?): AiWorkspaceProject? =
        assignment(sessionId)?.projectId?.let { id -> snapshot.projects.firstOrNull { it.id == id } }
    fun assistant(sessionId: String?): AiWorkspaceAssistant? =
        assignment(sessionId)?.assistantId?.let { id -> snapshot.assistants.firstOrNull { it.id == id } }
}

/** Zustand der KI-Seitenleiste – an das Konto gebunden; Antworten eines vorherigen Kontos werden verworfen. iOS: AIWorkspaceStore. */
class AiWorkspaceViewModel(private val client: AiWorkspaceClient = AiWorkspaceClient()) : ViewModel() {
    private val _uiState = MutableStateFlow(AiWorkspaceUiState())
    val uiState: StateFlow<AiWorkspaceUiState> = _uiState.asStateFlow()
    private var accountId: String? = null
    private var accountRevision = 0

    fun configure(userId: String?) {
        if (userId == accountId) return
        accountId = userId
        accountRevision++
        _uiState.value = AiWorkspaceUiState()
        if (userId != null) reload()
    }

    fun reload() {
        if (accountId == null) return
        val revision = accountRevision
        _uiState.update { it.copy(isLoading = true) }
        viewModelScope.launch {
            try {
                val loaded = client.load()
                if (revision != accountRevision) return@launch
                _uiState.update { state ->
                    // Lokal frisch angelegte Zuordnungen (noch ohne Nachricht) bleiben erhalten.
                    val merged = loaded.copy(assignments = state.snapshot.assignments + loaded.assignments)
                    state.copy(snapshot = merged, isLoading = false,
                        selectedProjectId = state.selectedProjectId?.takeIf { id -> merged.projects.any { it.id == id } })
                }
            } catch (error: CancellationException) {
                throw error
            } catch (error: Exception) {
                if (revision == accountRevision) _uiState.update { it.copy(isLoading = false, errorMessage = readable(error)) }
            }
        }
    }

    fun selectProject(projectId: String?) = _uiState.update { it.copy(selectedProjectId = projectId) }
    fun dismissError() = _uiState.update { it.copy(errorMessage = null) }

    /** Für die Chatfrage: nur Einträge, die es noch gibt. */
    fun selection(sessionId: String): AiWorkspaceSelection? {
        val state = _uiState.value
        val project = state.project(sessionId)
        val assistant = state.assistant(sessionId)
        if (project == null && assistant == null) return null
        return AiWorkspaceSelection(sessionId, project?.id, assistant?.id)
    }

    /** Neuer Chat in einem Projekt oder mit einem Assistenten: lokal sofort, der Server merkt es sich mit der ersten Nachricht. */
    fun attachNewSession(sessionId: String, projectId: String?, assistantId: String?) {
        val assignment = AiWorkspaceAssignment(projectId, assistantId)
        _uiState.update { state ->
            val key = sessionId.uppercase()
            val next = if (assignment.isEmpty) state.snapshot.assignments - key else state.snapshot.assignments + (key to assignment)
            state.copy(snapshot = state.snapshot.copy(assignments = next))
        }
    }

    fun moveToProject(sessionId: String, projectId: String?) {
        val key = sessionId.uppercase()
        val previous = _uiState.value.snapshot.assignments[key]
        setAssignment(key, (previous ?: AiWorkspaceAssignment()).copy(projectId = projectId))
        val revision = accountRevision
        viewModelScope.launch {
            try {
                client.moveToProject(key, projectId)
            } catch (error: CancellationException) {
                throw error
            } catch (error: Exception) {
                if (revision != accountRevision) return@launch
                setAssignment(key, previous ?: AiWorkspaceAssignment())
                _uiState.update { it.copy(errorMessage = readable(error)) }
            }
        }
    }

    fun saveProject(existing: AiWorkspaceProject?, name: String, instructions: String, icon: String, onDone: () -> Unit) =
        perform({ client.saveProject(existing, name, instructions, icon) }, onDone) { state, saved ->
            val projects = if (state.snapshot.projects.any { it.id == saved.id }) {
                state.snapshot.projects.map { if (it.id == saved.id) saved else it }
            } else listOf(saved) + state.snapshot.projects
            state.copy(snapshot = state.snapshot.copy(projects = projects))
        }

    fun saveAssistant(existing: AiWorkspaceAssistant?, name: String, instructions: String, icon: String,
                      starters: List<String>, onDone: () -> Unit) =
        perform({ client.saveAssistant(existing, name, instructions, icon, starters) }, onDone) { state, saved ->
            val assistants = if (state.snapshot.assistants.any { it.id == saved.id }) {
                state.snapshot.assistants.map { if (it.id == saved.id) saved else it }
            } else listOf(saved) + state.snapshot.assistants
            state.copy(snapshot = state.snapshot.copy(assistants = assistants))
        }

    fun deleteProject(project: AiWorkspaceProject) = perform({ client.deleteProject(project.id) }, {}) { state, _ ->
        val assignments = state.snapshot.assignments.mapValues { (_, value) ->
            if (value.projectId == project.id) value.copy(projectId = null) else value
        }.filterValues { !it.isEmpty }
        state.copy(snapshot = state.snapshot.copy(projects = state.snapshot.projects.filterNot { it.id == project.id },
            assignments = assignments), selectedProjectId = state.selectedProjectId?.takeIf { it != project.id })
    }

    fun deleteAssistant(assistant: AiWorkspaceAssistant) = perform({ client.deleteAssistant(assistant.id) }, {}) { state, _ ->
        val assignments = state.snapshot.assignments.mapValues { (_, value) ->
            if (value.assistantId == assistant.id) value.copy(assistantId = null) else value
        }.filterValues { !it.isEmpty }
        state.copy(snapshot = state.snapshot.copy(assistants = state.snapshot.assistants.filterNot { it.id == assistant.id },
            assignments = assignments))
    }

    private fun setAssignment(key: String, assignment: AiWorkspaceAssignment) = _uiState.update { state ->
        val next = if (assignment.isEmpty) state.snapshot.assignments - key else state.snapshot.assignments + (key to assignment)
        state.copy(snapshot = state.snapshot.copy(assignments = next))
    }

    private fun <T> perform(work: suspend () -> T, onDone: () -> Unit, apply: (AiWorkspaceUiState, T) -> AiWorkspaceUiState) {
        if (_uiState.value.isSaving) return
        val revision = accountRevision
        _uiState.update { it.copy(isSaving = true, errorMessage = null) }
        viewModelScope.launch {
            try {
                val value = work()
                if (revision != accountRevision) return@launch
                _uiState.update { apply(it, value).copy(isSaving = false) }
                onDone()
            } catch (error: CancellationException) {
                throw error
            } catch (error: Exception) {
                if (revision == accountRevision) _uiState.update { it.copy(isSaving = false, errorMessage = readable(error)) }
            }
        }
    }

    private fun readable(error: Exception): String =
        error.message?.takeIf { error is com.nash.skyos.data.AiWorkspaceException && it.isNotBlank() }
            ?: com.nash.skyos.data.AppTextResolver.string(com.nash.skyos.R.string.ai_workspace_invalid)
}
