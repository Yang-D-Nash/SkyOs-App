package com.nash.skyos.ui.screen

import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.MutableState
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.listSaver
import androidx.compose.runtime.saveable.rememberSaveable
import com.nash.skyos.data.ArtistPageBrand
import com.nash.skyos.data.ArtistPageUi
import com.nash.skyos.ui.model.ArtistPageEditorDraft

private val artistEditorDraftSaver = listSaver<ArtistPageEditorDraft, Any>(
    save = { listOf(it.name, it.editorUids.toList(), it.sourceName, it.sourceEditorUids.toList(), it.revision, it.generation) },
    restore = {
        @Suppress("UNCHECKED_CAST")
        ArtistPageEditorDraft(it[0] as String, (it[1] as List<String>).toSet(),
            it[2] as String, (it[3] as List<String>).toSet(), it[4] as Long, it[5] as Long)
    },
)

@Composable
internal fun rememberArtistEditorDraft(contextKey: String, page: ArtistPageUi): MutableState<ArtistPageEditorDraft> {
    val editors = if (page.brand == ArtistPageBrand.Nicma) page.editorUids.take(1).toSet() else page.editorUids.toSet()
    val state = rememberSaveable(contextKey, page.slug, stateSaver = artistEditorDraftSaver) {
        mutableStateOf(ArtistPageEditorDraft(page.artistName, editors))
    }
    LaunchedEffect(page.artistName, editors) {
        state.value = state.value.refreshed(page.artistName, editors)
    }
    return state
}
