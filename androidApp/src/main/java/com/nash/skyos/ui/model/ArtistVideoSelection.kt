package com.nash.skyos.ui.model

/** Public catalog focus only, not a playback state or durable viewing history. */
data class ArtistVideoSelection(val id: String = "", val url: String = "") {
    fun select(id: String, url: String): ArtistVideoSelection =
        if (id.isEmpty() || url.isEmpty()) this else ArtistVideoSelection(id, url)

    fun matches(id: String, url: String): Boolean = this.id.isNotEmpty() && this.id == id && this.url == url

    /** Loading/error snapshots cannot revoke a focus; a settled removed/ambiguous source can. */
    fun reconcile(sources: List<Pair<String, String>>, settled: Boolean): ArtistVideoSelection {
        if (!settled || id.isEmpty()) return this
        val candidates = sources.filter { it.first == id }
        return if (candidates.size == 1 && candidates.first().second == url) this else ArtistVideoSelection()
    }
}
