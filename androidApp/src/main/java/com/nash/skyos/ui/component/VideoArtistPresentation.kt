package com.nash.skyos.ui.component

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.nash.skyos.data.ArtistPageUi
import com.nash.skyos.ui.model.ArtistMediaHandoff
import com.nash.skyos.ui.model.ArtistMediaHandoffState
import com.nash.skyos.ui.model.MusicPreviewSession

/** Bounded native presentation owner. The parent supplies the current source and real tap identity. */
internal class VideoArtistPresentation(private val preview: MusicPreviewSession, private val currentGeneration: () -> Long) {
    private val state = ArtistMediaHandoffState()
    private var generation = currentGeneration()
    private var published by mutableStateOf<ArtistMediaHandoff?>(null)
    val active: ArtistMediaHandoff? get() = published?.takeIf { currentGeneration() == generation }

    fun bindAccount() {
        val next = currentGeneration()
        if (generation == next) return
        reset()
        generation = next
    }
    fun open(id: String, sourceVideoID: String, credit: String, pageID: String,
        pages: List<ArtistPageUi>, expectedGeneration: Long): Boolean {
        if (expectedGeneration != generation || currentGeneration() != generation) return false
        if (!state.open(id, sourceVideoID, credit, pageID, pages)) return false
        preview.pause()
        preview.beginArtistPresentation(id)
        published = state.active
        return true
    }
    fun close(id: String): Boolean {
        if (!state.close(id)) return false
        preview.endArtistPresentation(id)
        published = null
        return true
    }
    fun pauseUnavailable(id: String) { if (active?.id == id) preview.pause() }
    fun reset() {
        state.active?.id?.let(preview::endArtistPresentation)
        state.reset()
        published = null
    }
}
