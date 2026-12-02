package com.nash.skyos.ui.model

/** A local editor opening, not a category ID reused across multiple editing attempts. */
data class CatalogEditorAttempt(val id: String, val token: String)
data class CatalogImageDraftCheckpoint(val attempt: CatalogEditorAttempt, val originalURL: String) {
    fun canApply(current: CatalogEditorAttempt, imageURL: String): Boolean = attempt == current && originalURL == imageURL
}
