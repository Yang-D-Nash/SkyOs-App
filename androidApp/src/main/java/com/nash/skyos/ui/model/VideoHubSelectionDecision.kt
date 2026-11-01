package com.nash.skyos.ui.model

/** Selection identity outlives player recreation and transient/cache emptiness. No SDK IO. */
data class VideoHubSelectionDecision(
    val selectedId: String?,
    val isUnavailable: Boolean,
    val handledInitialSelection: Boolean,
    val shouldAutoplayInitialSelection: Boolean,
) {
    companion object {
        fun resolve(selectedId: String?, wasUnavailable: Boolean, initialId: String?,
            handledInitialSelection: Boolean, autoplayInitialSelection: Boolean,
            availableIds: List<String>, defaultId: String?, isAuthoritative: Boolean): VideoHubSelectionDecision {
            val requested = initialId?.trim()?.takeIf(String::isNotEmpty)
            if (!handledInitialSelection && requested != null) {
                val present = requested in availableIds
                return VideoHubSelectionDecision(requested,
                    !present && (isAuthoritative || wasUnavailable), isAuthoritative,
                    present && isAuthoritative && autoplayInitialSelection)
            }
            if (selectedId != null) {
                val present = selectedId in availableIds
                return VideoHubSelectionDecision(selectedId,
                    if (isAuthoritative) !present else wasUnavailable, handledInitialSelection, false)
            }
            val first = defaultId?.takeIf { it in availableIds } ?: availableIds.firstOrNull()
            return VideoHubSelectionDecision(first, false, handledInitialSelection, false)
        }
    }
}
