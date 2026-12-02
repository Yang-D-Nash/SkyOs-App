package com.nash.skyos.ui.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.nash.skyos.model.chat.ChatAdministrationRepository
import com.nash.skyos.model.chat.ChatOperations
import com.nash.skyos.model.chat.ChatReport
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Job
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

data class ChatAdministrationState(val reports: List<ChatReport> = emptyList(), val cursor: String? = null,
    val detail: ChatReport? = null, val operations: ChatOperations? = null, val busy: Boolean = false,
    val error: String? = null, val loaded: Boolean = false, val accessRevision: Long = 0,
    val resolutionConfirmed: Boolean = false)
class ChatAdministrationViewModel(repository: ChatAdministrationRepository) : ViewModel() {
    private val repository = com.nash.skyos.model.chat.SessionBoundChatAdministrationRepository(repository)
    private val mutable = MutableStateFlow(ChatAdministrationState())
    val state = mutable.asStateFlow()
    private var generation = 0L
    private var work: Job? = null
    private val stopObservation = this.repository.observeAccessChanges { clearPrivateState() }
    fun clearPrivateState() {
        generation++; work?.cancel(); work = null
        mutable.value = ChatAdministrationState(accessRevision = mutable.value.accessRevision + 1,
            error = "Sitzung oder Berechtigung geändert. Ansicht neu öffnen und Serverstand laden.")
    }
    override fun onCleared() { stopObservation(); clearPrivateState(); super.onCleared() }
    private fun operation(body: suspend () -> Unit) {
        if (mutable.value.busy) return
        mutable.update { it.copy(busy = true, error = null) }
        val identity = generation
        work = viewModelScope.launch {
            try { body() } catch (cancel: CancellationException) { throw cancel }
            catch (error: Exception) { if (identity == generation) mutable.update { it.copy(error = error.localizedMessage ?: "Aktion nicht abgeschlossen. Bitte Serverstand neu laden.") } }
            finally { if (identity == generation) mutable.update { it.copy(busy = false) } }
        }
    }
    fun reports(more: Boolean = false) = operation {
        mutable.update { it.copy(resolutionConfirmed = false) }
        val page = repository.reports(if (more) mutable.value.cursor else null)
        mutable.update { it.copy(reports = if (more) (it.reports + page.items).distinctBy(ChatReport::id) else page.items,
            cursor = page.cursor, loaded = true) }
    }
    fun open(id: String) = operation {
        mutable.update { it.copy(detail = null, resolutionConfirmed = false) }
        val detail = repository.detail(id)
        mutable.update { it.copy(detail = detail) }
    }
    fun resolve(decision: String, note: String, expectedReport: ChatReport, completed: () -> Unit) = operation {
        val report = requireNotNull(mutable.value.detail)
        require(report.id == expectedReport.id && report.revision == expectedReport.revision && report.status == "open") {
            "Die Meldung hat sich geändert. Lade den Stand neu; es wurde kein Prüfergebnis übermittelt."
        }
        require(decision in listOf("dismiss", "suspend") && note.isNotBlank() && note.length <= 500) {
            "Prüfergebnis und Begründung prüfen: 1–500 Zeichen sind erforderlich."
        }
        mutable.update { it.copy(resolutionConfirmed = false) }
        repository.resolve(report, decision, note.trim())
        mutable.update { it.copy(detail = null, resolutionConfirmed = true) }
        completed()
        try {
            val page = repository.reports(null)
            mutable.update { it.copy(reports = page.items, cursor = page.cursor) }
        } catch (cancel: CancellationException) { throw cancel }
        catch (_: Exception) {
            mutable.update { it.copy(error = "Prüfergebnis gespeichert. Die Übersicht konnte noch nicht aktualisiert werden. Bitte lade sie erneut.") }
        }
    }
    fun operations(action: String = "status", policy: Map<String, Long>? = null, note: String? = null,
        completed: (ChatOperations) -> Unit = {}) = operation {
        val revision = if (action == "status") null else requireNotNull(mutable.value.operations).revision
        val snapshot = repository.operations(action, revision, policy, note?.trim())
        mutable.update { it.copy(operations = snapshot) }; completed(snapshot)
    }
}
