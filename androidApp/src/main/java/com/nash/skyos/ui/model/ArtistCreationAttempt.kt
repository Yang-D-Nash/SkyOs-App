package com.nash.skyos.ui.model

class ArtistCreationAttempt private constructor(val draft: String, val name: String) {
    fun shouldClear(currentDraft: String, succeeded: Boolean, contextIsCurrent: Boolean): Boolean =
        succeeded && contextIsCurrent && currentDraft == draft
    companion object {
        fun begin(draft: String, isSaving: Boolean): ArtistCreationAttempt? {
            val name = draft.trim().take(64).trim()
            return if (isSaving || name.isEmpty()) null else ArtistCreationAttempt(draft, name)
        }
    }
}
