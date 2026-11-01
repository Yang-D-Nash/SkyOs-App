package com.nash.skyos.ui.viewmodel

import androidx.lifecycle.ViewModel
import com.nash.skyos.ui.model.MusicPreviewSession
import com.nash.skyos.ui.model.MusicPreviewTransport

/** Activity-scoped lifetime; route changes and offscreen LazyColumn items do not own the player. */
class MusicPreviewSessionViewModel(transport: MusicPreviewTransport,
    currentAccountGeneration: (() -> Long)? = null) : ViewModel() {
    val session = MusicPreviewSession(transport, currentAccountGeneration)
    override fun onCleared() { session.close() }
}
