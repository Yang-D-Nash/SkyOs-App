package com.nash.skyos.ui.viewmodel

import com.nash.skyos.data.AiPersona
import com.nash.skyos.data.AiPersonaClient
import com.nash.skyos.data.AiPersonaMatcher
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Job
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

data class AiPersonaSelectionState(
    val personas: List<AiPersona> = emptyList(),
    val selectedId: String? = null,
    val isLoading: Boolean = false,
    val errorMessage: String? = null,
    /** Entwurf, für den der Vorschlag weggeklickt wurde (kein erneutes Nachfragen beim selben Text). */
    val dismissedSuggestionKey: String? = null,
) {
    val selected: AiPersona? get() = personas.firstOrNull { it.id == selectedId }

    /** Ein Treffer: „Meinst du …?“. Mehrere: „Wen meinst du?“. Ausgewählt wird nie automatisch. */
    fun suggestions(draft: String): List<AiPersona> {
        if (AiPersonaMatcher.normalized(draft) == dismissedSuggestionKey) return emptyList()
        val found = AiPersonaMatcher.matches(draft, personas)
        return if (found.any { it.id == selectedId }) emptyList() else found
    }
}

/**
 * Personen-Auswahl im Bild-Chat – an das Konto gebunden; Antworten eines vorherigen Kontos werden verworfen.
 * Gehört dem AiViewModel (dessen Scope), gilt nur für Bilder und bleibt bis zum Entfernen bestehen.
 */
class AiPersonaSelectionController(
    private val scope: CoroutineScope,
    private val client: AiPersonaClient = AiPersonaClient(),
) {
    companion object {
        /**
         * Release-Schalter für Personenbilder (Owner-Entscheidung 06.12.2026): Das lokale FLUX.2 Klein 4B trifft die
         * Gesichter der Crew nicht. Bis es eine Lösung gibt (z. B. LoRA pro Person), lädt die App keine Personas,
         * zeigt keine Vorschläge/Auswahl und sendet nie eine Referenz. iOS: `AIPersonaSelectionStore.isAvailable`.
         */
        const val AVAILABLE = false
    }

    private val _state = MutableStateFlow(AiPersonaSelectionState())
    val state: StateFlow<AiPersonaSelectionState> = _state.asStateFlow()
    private var accountId: String? = null
    private var accountGeneration = 0
    private var loadJob: Job? = null

    fun configure(userId: String?) {
        if (userId == accountId) return
        accountId = userId
        accountGeneration += 1
        loadJob?.cancel()
        _state.value = AiPersonaSelectionState()
        if (userId != null && AVAILABLE) reload()
    }

    fun reload() {
        if (accountId == null || !AVAILABLE) return
        val generation = accountGeneration
        loadJob?.cancel()
        _state.update { it.copy(isLoading = true) }
        loadJob = scope.launch {
            try {
                val loaded = client.listSelectable()
                if (generation != accountGeneration) return@launch
                _state.update { state ->
                    state.copy(personas = loaded, isLoading = false, errorMessage = null,
                        selectedId = state.selectedId?.takeIf { id -> loaded.any { it.id == id } })
                }
            } catch (error: Throwable) {
                if (error is CancellationException) throw error
                if (generation != accountGeneration) return@launch
                _state.update { it.copy(isLoading = false, errorMessage = error.message) }
            }
        }
    }

    fun select(persona: AiPersona?) {
        _state.update { state -> state.copy(selectedId = persona?.id?.takeIf { id -> state.personas.any { it.id == id } }) }
    }

    fun dismissSuggestions(draft: String) {
        _state.update { it.copy(dismissedSuggestionKey = AiPersonaMatcher.normalized(draft)) }
    }
}
