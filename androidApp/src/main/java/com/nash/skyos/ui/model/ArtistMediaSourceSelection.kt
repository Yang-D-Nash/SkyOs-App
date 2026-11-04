package com.nash.skyos.ui.model

/** Checks a tap against the parent's latest loaded source, not a captured row or guessed title credit. */
object ArtistMediaSourceSelection {
    fun allows(sourceVideoID: String, selectedVideoID: String?, unavailable: Boolean, currentVideoID: String?,
        currentCredits: List<String>, credit: String, editorBusy: Boolean = false): Boolean = sourceVideoID.isNotBlank() && !unavailable && !editorBusy &&
        sourceVideoID == selectedVideoID && sourceVideoID == currentVideoID && credit in currentCredits
}
