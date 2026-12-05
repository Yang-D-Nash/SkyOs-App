package com.nash.skyos.ui.viewmodel

import android.app.Application
import android.net.Uri
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.functions.FirebaseFunctionsException
import com.nash.skyos.data.CoWriterMedia
import com.nash.skyos.data.CoWriterMediaKind
import com.nash.skyos.data.CoWriterMode
import com.nash.skyos.data.CoWriterLibraryEntry
import com.nash.skyos.data.CoWriterLibraryKind
import com.nash.skyos.data.CoWriterResult
import com.nash.skyos.data.CoWriterStyleProfile
import com.nash.skyos.data.SongwritingCoWriterClient
import com.nash.skyos.data.SongwritingMaterialPreparer
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Job
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

enum class CoWriterPhase { Idle, Preparing, Working, Failed }
enum class CoWriterLibrarySave { Idle, Saving, Saved, Failed }

data class CoWriterUiState(
    val mode: CoWriterMode = CoWriterMode.Rhymes,
    val input: String = "",
    val notes: String = "",
    val bpm: Int = 90,
    val bars: Int = 16,
    val useProfile: Boolean = true,
    /** Passende Einträge aus „Dein Gedächtnis“ mitgeben (Server wählt höchstens 6 aus). */
    val useLibrary: Boolean = true,
    val librarySave: CoWriterLibrarySave = CoWriterLibrarySave.Idle,
    val librarySaveError: String? = null,
    val media: List<CoWriterMedia> = emptyList(),
    val phase: CoWriterPhase = CoWriterPhase.Idle,
    val error: String? = null,
    val attachmentNotice: String? = null,
    val result: CoWriterResult? = null,
    val profile: CoWriterStyleProfile? = null,
    /** Letzter vom Server gebuchter Stand; vor der ersten Anfrage unbekannt (dann keine Zahl). */
    val lastUsage: com.nash.skyos.data.AiUsageSnapshot? = null,
) {
    val isBusy get() = phase == CoWriterPhase.Preparing || phase == CoWriterPhase.Working
    /** Credits dieser Anfrage; spiegelt `coWriterCreditCost` (functions/src/songwriting). Verbindlich bucht der Server. */
    val creditCost: Int get() =
        if (mode in setOf(CoWriterMode.Style, CoWriterMode.Material, CoWriterMode.Image) || notes.isNotBlank() || media.isNotEmpty()) 10 else 5
    val canSend: Boolean get() {
        if (isBusy) return false
        val hasNotes = notes.isNotBlank()
        return when (mode) {
            CoWriterMode.Image -> media.any { it.kind == CoWriterMediaKind.Image }
            CoWriterMode.Material -> hasNotes || media.isNotEmpty()
            CoWriterMode.Style -> input.trim().length >= 80 || hasNotes
            else -> input.isNotBlank() || hasNotes || media.isNotEmpty()
        }
    }
}

/** iOS: SongwritingCoWriterViewModel. Antworten sind an Konto und Anfrage gebunden; Veraltetes wird verworfen. */
class SongwritingCoWriterViewModel(application: Application) : AndroidViewModel(application) {
    private val client = SongwritingCoWriterClient()
    private val preparer = SongwritingMaterialPreparer(application.contentResolver, application.cacheDir)
    private val _state = MutableStateFlow(CoWriterUiState())
    val state: StateFlow<CoWriterUiState> = _state.asStateFlow()
    private var accountId: String? = null
    private var token = 0L
    private var work: Job? = null

    fun bindAccount() {
        val uid = FirebaseAuth.getInstance().currentUser?.uid
        if (uid == accountId) return
        accountId = uid
        work?.cancel()
        val current = ++token
        _state.value = CoWriterUiState()
        if (uid == null) return
        viewModelScope.launch {
            val profile = runCatching { client.loadProfile() }.getOrNull()
            if (current == token) _state.update { it.copy(profile = profile) }
        }
    }

    fun setMode(mode: CoWriterMode) = _state.update { it.copy(mode = mode) }
    fun setInput(value: String) = _state.update { it.copy(input = value.take(6000)) }
    fun setNotes(value: String) = _state.update { it.copy(notes = value.take(8000)) }
    fun setBpm(value: Int) = _state.update { it.copy(bpm = value.coerceIn(50, 220)) }
    fun setBars(value: Int) = _state.update { it.copy(bars = value.coerceIn(2, 64)) }
    fun setUseProfile(value: Boolean) = _state.update { it.copy(useProfile = value) }
    fun setUseLibrary(value: Boolean) = _state.update { it.copy(useLibrary = value) }
    /** Vom Gedächtnis-Blatt geändertes oder gelöschtes Profil übernehmen. */
    fun applyProfile(profile: CoWriterStyleProfile?) = _state.update { it.copy(profile = profile) }

    /** Ergebnis als Eintrag in „Dein Gedächtnis“ sichern (Server prüft die Tarifgrenze). */
    fun saveResultToLibrary() {
        val state = _state.value
        val result = state.result ?: return
        if (state.librarySave == CoWriterLibrarySave.Saving || state.librarySave == CoWriterLibrarySave.Saved) return
        val kind = when (result.mode) {
            CoWriterMode.Image -> CoWriterLibraryKind.Scene
            CoWriterMode.Material -> CoWriterLibraryKind.Idea
            else -> CoWriterLibraryKind.Text
        }
        val topic = state.input.trim()
        val title = (if (topic.isEmpty()) result.mode.title else "${result.mode.title}: ${topic.take(50)}").take(CoWriterLibraryEntry.TITLE_MAX)
        val text = result.lines.joinToString("\n") { if (it.trim() == "—") "" else it }.take(CoWriterLibraryEntry.TEXT_MAX)
        val current = token
        _state.update { it.copy(librarySave = CoWriterLibrarySave.Saving, librarySaveError = null) }
        viewModelScope.launch {
            try {
                client.saveLibraryEntry(null, kind, title, text, result.tags)
                if (current == token) _state.update { it.copy(librarySave = CoWriterLibrarySave.Saved) }
            } catch (error: CancellationException) {
                throw error
            } catch (error: Exception) {
                if (current == token) _state.update { it.copy(librarySave = CoWriterLibrarySave.Failed, librarySaveError = libraryMessage(error)) }
            }
        }
    }
    fun remove(item: CoWriterMedia) = _state.update { state -> state.copy(media = state.media.filterNot { it.id == item.id }) }

    fun send() {
        val request = _state.value
        if (!request.canSend) return
        val current = ++token
        _state.update { it.copy(phase = CoWriterPhase.Working, error = null) }
        work = viewModelScope.launch {
            try {
                val result = client.generate(request.mode, request.input.trim(), request.notes.trim(), request.media,
                    request.bpm, request.bars, request.useProfile, request.useLibrary)
                if (current != token) return@launch
                _state.update { it.copy(result = result, profile = result.profile ?: it.profile, phase = CoWriterPhase.Idle,
                    lastUsage = result.usage ?: it.lastUsage,
                    librarySave = CoWriterLibrarySave.Idle, librarySaveError = null) }
            } catch (error: CancellationException) {
                throw error
            } catch (error: Exception) {
                if (current == token) _state.update { it.copy(phase = CoWriterPhase.Failed, error = message(error)) }
            }
        }
    }

    fun cancel() {
        work?.cancel()
        token++
        _state.update { it.copy(phase = CoWriterPhase.Idle) }
    }

    fun clearProfile() {
        val current = token
        viewModelScope.launch {
            runCatching { client.clearProfile() }
                .onSuccess { if (current == token) _state.update { it.copy(profile = null) } }
                .onFailure { error -> if (current == token) _state.update { it.copy(phase = CoWriterPhase.Failed, error = message(error)) } }
        }
    }

    fun addVisuals(uris: List<Uri>) = attach {
        uris.flatMapIndexed { index, uri ->
            val type = getApplication<Application>().contentResolver.getType(uri).orEmpty()
            if (type.startsWith("video/")) preparer.video(uri, "Video ${index + 1}")
            else listOf(preparer.image(uri, "Foto ${index + 1}"))
        }
    }

    fun addAudio(uri: Uri) = attach { listOf(preparer.audio(uri, "Sprachmemo")) }

    private fun attach(load: suspend () -> List<CoWriterMedia>) {
        if (_state.value.isBusy) return
        val current = token
        _state.update { it.copy(phase = CoWriterPhase.Preparing, attachmentNotice = null) }
        viewModelScope.launch {
            val added = runCatching { load() }
            if (current != token) return@launch
            added.onSuccess { accept(it) }
                .onFailure { error -> _state.update { it.copy(attachmentNotice = error.message ?: "Die Datei konnte nicht gelesen werden.") } }
            _state.update { it.copy(phase = CoWriterPhase.Idle) }
        }
    }

    /** Server-Grenzen schon in der App: höchstens 4 Bilder, 2 Tonspuren, ~6 MB. */
    private fun accept(added: List<CoWriterMedia>) {
        var skipped = 0
        val media = _state.value.media.toMutableList()
        for (item in added) {
            val limit = if (item.kind == CoWriterMediaKind.Image) MAX_IMAGES else MAX_AUDIO
            val bytes = media.sumOf { it.bytes.size } + item.bytes.size
            if (media.count { it.kind == item.kind } >= limit || bytes > MAX_MEDIA_BYTES) skipped++ else media += item
        }
        _state.update { it.copy(media = media, attachmentNotice = if (skipped > 0)
            "$skipped Anhang${if (skipped == 1) "" else "e"} passte${if (skipped == 1) "" else "n"} nicht mehr – höchstens 4 Bilder und 2 Tonspuren." else null) }
    }

    private fun message(error: Throwable): String = when ((error as? FirebaseFunctionsException)?.code) {
        FirebaseFunctionsException.Code.INVALID_ARGUMENT, FirebaseFunctionsException.Code.FAILED_PRECONDITION ->
            error.message ?: GENERIC
        FirebaseFunctionsException.Code.RESOURCE_EXHAUSTED -> "Dein KI-Kontingent ist für heute aufgebraucht."
        FirebaseFunctionsException.Code.UNAUTHENTICATED -> "Bitte melde dich an, um den Co-Writer zu nutzen."
        FirebaseFunctionsException.Code.PERMISSION_DENIED -> "Für den Co-Writer brauchst du KI-Zugang und die KI-Datenfreigabe."
        else -> GENERIC
    }

    companion object {
        /** Bibliotheksfehler: Tarifgrenze und Eingabefehler bringen eine verständliche Servermeldung mit. */
        fun libraryMessage(error: Throwable): String = when ((error as? FirebaseFunctionsException)?.code) {
            FirebaseFunctionsException.Code.RESOURCE_EXHAUSTED, FirebaseFunctionsException.Code.INVALID_ARGUMENT,
            FirebaseFunctionsException.Code.NOT_FOUND -> error.message ?: GENERIC
            FirebaseFunctionsException.Code.PERMISSION_DENIED -> "Für den Co-Writer brauchst du KI-Zugang und die KI-Datenfreigabe."
            else -> GENERIC
        }
        const val MAX_IMAGES = 4
        const val MAX_AUDIO = 2
        const val MAX_MEDIA_BYTES = 6_200_000
        private const val GENERIC = "Der Co-Writer ist gerade nicht erreichbar. Bitte gleich noch einmal."
    }
}
