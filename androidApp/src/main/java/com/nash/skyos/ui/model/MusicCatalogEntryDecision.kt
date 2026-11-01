package com.nash.skyos.ui.model

/** A valid entry's selection and viewport intentions are independent. No provider/UI IO. */
data class MusicCatalogEntryDecision(
    val requestedArtist: String,
    val shouldSelectArtist: Boolean,
    val shouldResetContext: Boolean,
    val handledRevision: Long,
) {
    companion object {
        fun resolve(
            requestedArtist: String?,
            selectedArtist: String,
            requestRevision: Long,
            handledRevision: Long,
            identity: (String) -> String,
        ): MusicCatalogEntryDecision? {
            val requested = requestedArtist?.trim()?.takeIf { it.isNotBlank() } ?: return null
            return MusicCatalogEntryDecision(
                requestedArtist = requested,
                shouldSelectArtist = identity(requested) != identity(selectedArtist),
                shouldResetContext = requestRevision != handledRevision,
                handledRevision = requestRevision,
            )
        }
    }
}
