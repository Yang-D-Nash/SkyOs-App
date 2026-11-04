package com.nash.skyos.ui.model

/** Explicit native presentation permission, not a route-name guess or a play command. */
class ArtistMediaPreviewGate {
    var activeID: String? = null
        private set
    fun begin(id: String) { if (id.isNotEmpty()) activeID = id }
    fun end(id: String): Boolean {
        if (activeID != id) return false
        activeID = null
        return true
    }
    fun reset() { activeID = null }
    fun allows(rootVisible: Boolean): Boolean = rootVisible || activeID != null
}
