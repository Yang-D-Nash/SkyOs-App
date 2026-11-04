package com.nash.skyos.ui.model

/** Local presentation state, not loading truth, playback authority or an artist access grant. */
enum class ArtistCatalogPane(val rawValue: String) { Songs("songs"), Videos("videos") }

data class ArtistCatalogWorkspaceState(
    val contextID: String,
    val pane: ArtistCatalogPane = ArtistCatalogPane.Songs,
    val trackLimit: Int = 4,
) {
    init { require(trackLimit >= 4) { "Use restore for persisted presentation values" } }

    /** Display-name changes preserve state; another stable page starts a new workspace. */
    fun enter(contextID: String): ArtistCatalogWorkspaceState =
        if (this.contextID == contextID) this else ArtistCatalogWorkspaceState(contextID)

    fun select(pane: ArtistCatalogPane): ArtistCatalogWorkspaceState = copy(pane = pane)

    /** Empty/error/shrinking data does not consume the retained window. Addition is saturated. */
    fun showMore(total: Int): ArtistCatalogWorkspaceState {
        if (total <= trackLimit) return this
        val expanded = if (trackLimit > Int.MAX_VALUE - 6) Int.MAX_VALUE else trackLimit + 6
        return copy(trackLimit = minOf(total, expanded))
    }

    fun showFewer(): ArtistCatalogWorkspaceState = copy(trackLimit = 4)

    fun visibleTrackCount(total: Int): Int = minOf(total.coerceAtLeast(0), trackLimit)

    companion object {
        /** Validate restored values before constructing the native pane/window state. */
        fun restore(contextID: String, paneRaw: String?, trackLimit: Int?): ArtistCatalogWorkspaceState =
            ArtistCatalogWorkspaceState(contextID,
                ArtistCatalogPane.entries.firstOrNull { it.rawValue == paneRaw } ?: ArtistCatalogPane.Songs,
                trackLimit?.takeIf { it >= 4 } ?: 4)
    }
}
