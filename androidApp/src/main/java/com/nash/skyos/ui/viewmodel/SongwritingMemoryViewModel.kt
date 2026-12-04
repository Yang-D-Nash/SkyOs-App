package com.nash.skyos.ui.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.google.firebase.auth.FirebaseAuth
import com.nash.skyos.data.CoWriterLibraryEntry
import com.nash.skyos.data.CoWriterLibraryKind
import com.nash.skyos.data.CoWriterStyleProfile
import com.nash.skyos.data.SongwritingCoWriterClient
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.async
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

data class SongwritingMemoryUiState(
    val entries: List<CoWriterLibraryEntry> = emptyList(),
    /** null = unbegrenzt (Owner, Crew). */
    val limit: Int? = null,
    val profile: CoWriterStyleProfile? = null,
    val isLoading: Boolean = false,
    val isSaving: Boolean = false,
    val error: String? = null,
) {
    val isFull: Boolean get() = limit?.let { entries.size >= it } ?: false
    val countLabel: String get() = limit?.let { "${entries.size} von $it" } ?: "${entries.size}"
}

/** „Dein Gedächtnis“: Stil-Profil und Bibliothek; an das Konto gebunden. iOS: SongwritingMemoryViewModel. */
class SongwritingMemoryViewModel(private val client: SongwritingCoWriterClient = SongwritingCoWriterClient()) : ViewModel() {
    private val _state = MutableStateFlow(SongwritingMemoryUiState())
    val state: StateFlow<SongwritingMemoryUiState> = _state.asStateFlow()
    private var accountId: String? = null
    private var token = 0L

    fun bindAccount() {
        val uid = FirebaseAuth.getInstance().currentUser?.uid
        if (uid == accountId) return
        accountId = uid
        token++
        _state.value = SongwritingMemoryUiState()
        if (uid != null) reload()
    }

    fun reload() {
        val current = token
        _state.update { it.copy(isLoading = true) }
        viewModelScope.launch {
            try {
                val library = async { client.loadLibrary() }
                val profile = async { client.loadProfile() }
                val snapshot = library.await()
                val loadedProfile = profile.await()
                if (current == token) _state.update {
                    it.copy(entries = snapshot.entries, limit = snapshot.limit, profile = loadedProfile, isLoading = false)
                }
            } catch (error: CancellationException) {
                throw error
            } catch (error: Exception) {
                if (current == token) _state.update {
                    it.copy(isLoading = false, error = SongwritingCoWriterViewModel.libraryMessage(error))
                }
            }
        }
    }

    fun save(existing: CoWriterLibraryEntry?, kind: CoWriterLibraryKind, title: String, text: String, tags: List<String>,
             onDone: () -> Unit) = perform(onDone) {
        val saved = client.saveLibraryEntry(existing?.id, kind, title, text, tags)
        return@perform { state -> state.copy(entries = listOf(saved) + state.entries.filterNot { it.id == saved.id }) }
    }

    fun delete(entry: CoWriterLibraryEntry) = perform({}) {
        client.deleteLibraryEntry(entry.id)
        return@perform { state -> state.copy(entries = state.entries.filterNot { it.id == entry.id }) }
    }

    fun clearLibrary() = perform({}) {
        client.clearLibrary()
        return@perform { state -> state.copy(entries = emptyList()) }
    }

    fun saveProfile(text: String, onDone: () -> Unit) = perform(onDone) {
        val saved = client.saveProfile(text)
        return@perform { state -> state.copy(profile = saved) }
    }

    fun clearProfile() = perform({}) {
        client.clearProfile()
        return@perform { state -> state.copy(profile = null) }
    }

    fun dismissError() = _state.update { it.copy(error = null) }

    /** `work` liefert die Zustandsänderung; sie wird nur übernommen, wenn das Konto noch dasselbe ist. */
    private fun perform(onDone: () -> Unit, work: suspend () -> (SongwritingMemoryUiState) -> SongwritingMemoryUiState) {
        if (_state.value.isSaving) return
        val current = token
        _state.update { it.copy(isSaving = true, error = null) }
        viewModelScope.launch {
            try {
                val apply = work()
                if (current != token) return@launch
                _state.update { apply(it).copy(isSaving = false) }
                onDone()
            } catch (error: CancellationException) {
                throw error
            } catch (error: Exception) {
                if (current == token) _state.update {
                    it.copy(isSaving = false, error = SongwritingCoWriterViewModel.libraryMessage(error))
                }
            }
        }
    }
}
