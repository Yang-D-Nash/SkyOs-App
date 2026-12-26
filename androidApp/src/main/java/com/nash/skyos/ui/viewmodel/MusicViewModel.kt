package com.nash.skyos.ui.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.nash.skyos.R
import com.nash.skyos.data.AppMusicCatalogSource
import com.nash.skyos.data.AppTextResolver
import com.nash.skyos.model.music.MusicCatalogSource
import com.nash.skyos.ui.model.MusicUiState
import com.nash.skyos.ui.model.mergeZweizweiMusicArtists
import com.nash.skyos.ui.model.musicArtistKey
import com.skydown.shared.model.Track
import kotlinx.coroutines.flow.collectLatest
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import kotlinx.coroutines.Job
import kotlinx.coroutines.isActive

class MusicViewModel(private val source: MusicCatalogSource = AppMusicCatalogSource()) : ViewModel() {
    private val _uiState = MutableStateFlow(MusicUiState())
    val uiState: StateFlow<MusicUiState> = _uiState.asStateFlow()
    private var tracksJob: Job? = null
    private var tracksRequestRevision = 0L

    init {
        selectArtist(_uiState.value.selectedArtist)

        viewModelScope.launch {
            source.artistNames.collectLatest { names ->
                val artists = source.artistOptions(mergeZweizweiMusicArtists(names))
                val selected = source.displayArtistName(_uiState.value.selectedArtist)
                if (selected != _uiState.value.selectedArtist) selectArtist(selected)
                _uiState.update { state ->
                    // A page refresh changes options, never the listener's current context.
                    val available = if (artists.any { musicArtistKey(it) == musicArtistKey(state.selectedArtist) }) {
                        artists
                    } else {
                        artists + state.selectedArtist
                    }
                    state.copy(
                        availableArtists = available,
                    )
                }
            }
        }

        viewModelScope.launch {
            var observedConnection = false
            source.spotifyConnected.collectLatest { connected ->
                val connectionChanged = observedConnection && connected != _uiState.value.isSpotifyConnected
                observedConnection = true
                setSpotifyConnectionState(connected)

                val currentState = _uiState.value
                if (connectionChanged && currentState.tracks.isEmpty() && !currentState.isLoading) {
                    selectArtist(_uiState.value.selectedArtist)
                }
            }
        }
    }

    fun selectArtist(artist: String) {
        val requestedArtist = source.displayArtistName(artist).trim().takeIf { it.isNotEmpty() } ?: return
        val requestRevision = ++tracksRequestRevision
        tracksJob?.cancel()
        setArtistLoading(requestedArtist)
        tracksJob = viewModelScope.launch {
            source.fetchTracks(requestedArtist)
                .onSuccess { tracks ->
                    if (requestRevision != tracksRequestRevision || !isActive) return@onSuccess
                    applyTrackLoadSuccess(requestedArtist, tracks)
                }
                .onFailure {
                    if (requestRevision != tracksRequestRevision || !isActive) return@onFailure
                    applyTrackLoadFailure(
                        artist = requestedArtist,
                        message = AppTextResolver.string(R.string.music_ui_catalog_error),
                    )
                }
        }
    }

    fun disconnectSpotify() {
        source.disconnectSpotify()
    }

    fun clearSpotifyError() {
        source.clearSpotifyError()
        _uiState.update { it.copy(errorMessage = null) }
    }

    private fun setSpotifyConnectionState(connected: Boolean) {
        _uiState.update { it.copy(isSpotifyConnected = connected) }
    }

    private fun setArtistLoading(artist: String) {
        _uiState.update {
            it.copy(
                selectedArtist = artist,
                availableArtists = if (it.availableArtists.any { name -> musicArtistKey(name) == musicArtistKey(artist) }) {
                    it.availableArtists
                } else {
                    it.availableArtists + artist
                },
                isLoading = true,
                tracks = emptyList(),
                errorMessage = null,
            )
        }
    }

    private fun applyTrackLoadSuccess(artist: String, tracks: List<Track>) {
        if (_uiState.value.selectedArtist != artist) return
        _uiState.update {
            it.copy(
                selectedArtist = artist,
                isLoading = false,
                tracks = tracks,
                errorMessage = null,
            )
        }
    }

    private fun applyTrackLoadFailure(artist: String, message: String) {
        if (_uiState.value.selectedArtist != artist) return
        _uiState.update {
            it.copy(
                selectedArtist = artist,
                isLoading = false,
                tracks = emptyList(),
                errorMessage = message,
            )
        }
    }

    override fun onCleared() {
        tracksRequestRevision += 1
        tracksJob?.cancel()
        super.onCleared()
    }
}
