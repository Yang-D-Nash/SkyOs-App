package com.nash.skyos.ui.model

import com.nash.skyos.data.ArtistCatalogIdentity
import com.nash.skyos.data.ArtistPageUi

data class ArtistMediaLink(val credit: String, val title: String, val pageID: String?)
data class ArtistMediaHandoff(val id: String, val sourceVideoID: String, val credit: String, val pageID: String)

/** One public presentation, no navigation/player/account IO. Parent validates the current source and session. */
class ArtistMediaHandoffState {
    var active: ArtistMediaHandoff? = null
        private set
    private var lastHandledRequestID: String? = null

    fun open(id: String, sourceVideoID: String, credit: String, pageID: String, pages: List<ArtistPageUi>): Boolean {
        if (active != null || id.isBlank() || id == lastHandledRequestID) return false
        lastHandledRequestID = id
        if (sourceVideoID.isBlank() || pageID.isBlank()) return false
        val page = unique(pages, credit) ?: return false
        if (page.slug != pageID) return false
        active = ArtistMediaHandoff(id, sourceVideoID, credit, pageID)
        return true
    }
    fun close(id: String): Boolean {
        if (active?.id != id) return false
        active = null
        return true
    }
    fun reset() { active = null }
    fun target(pages: List<ArtistPageUi>): ArtistPageUi? = active?.let { request ->
        pages.singleOrNull { !it.isPlaceholder && it.slug == request.pageID }
    }

    companion object {
        private fun names(page: ArtistPageUi): List<String> = ArtistCatalogIdentity.names(page.artistName, page.catalogArtistNames)
        private fun unique(pages: List<ArtistPageUi>, credit: String): ArtistPageUi? {
            val key = ArtistCatalogIdentity.key(credit)
            if (key.isEmpty()) return null
            return pages.filter { !it.isPlaceholder && names(it).any { name -> ArtistCatalogIdentity.key(name) == key } }
                .distinctBy { it.slug }.singleOrNull()
        }
        fun links(credits: List<String>, pages: List<ArtistPageUi>): List<ArtistMediaLink> {
            val emittedPages = mutableSetOf<String>()
            return credits.distinct().mapNotNull { credit ->
                if (credit.isBlank()) return@mapNotNull null
                val page = unique(pages, credit) ?: return@mapNotNull ArtistMediaLink(credit, credit, null)
                if (!emittedPages.add(page.slug)) return@mapNotNull null
                val title = if (unique(pages, page.artistName)?.slug == page.slug) page.artistName
                    else "${page.artistName} · $credit"
                ArtistMediaLink(credit, title, page.slug)
            }
        }
    }
}
