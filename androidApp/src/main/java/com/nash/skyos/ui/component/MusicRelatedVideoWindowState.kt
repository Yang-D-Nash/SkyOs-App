package com.nash.skyos.ui.component

import androidx.compose.runtime.Composable
import androidx.compose.runtime.MutableState
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.listSaver
import androidx.compose.runtime.saveable.rememberSaveable
import com.nash.skyos.ui.model.MusicRelatedVideoWindow

/** Only two UI values in saved instance state; no player, catalog or new disk/cloud adapter. */
internal fun musicRelatedVideoWindowSaver() = listSaver<MusicRelatedVideoWindow, Any>(
    save = { listOf(it.expanded, it.page) },
    restore = { MusicRelatedVideoWindow.restore(it.getOrNull(0) as? Boolean ?: false, it.getOrNull(1) as? Int ?: 0) })

@Composable
internal fun rememberMusicRelatedVideoWindow(): MutableState<MusicRelatedVideoWindow> {
    val saver = remember { musicRelatedVideoWindowSaver() }
    return rememberSaveable(stateSaver = saver) { mutableStateOf(MusicRelatedVideoWindow.initial()) }
}
