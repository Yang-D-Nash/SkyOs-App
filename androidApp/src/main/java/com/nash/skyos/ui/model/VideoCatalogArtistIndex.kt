package com.nash.skyos.ui.model

import com.nash.skyos.data.ArtistCatalogIdentity
import com.nash.skyos.data.ArtistPageUi

/** One immutable index per loaded registry snapshot; option IDs are UI keys, never parsed saved values. */
class VideoCatalogArtistIndex(pages: List<ArtistPageUi>) {
    data class Option(val id: String, val title: String, val artist: String, val pageID: String)
    private data class Entry(val id: String, val title: String, val names: List<String>)
    private val registryEntries = pages.filter { !it.isPlaceholder }.distinctBy { it.slug }.map { page ->
        Entry(page.slug, page.artistName, (page.catalogArtistNames.takeIf(ArtistCatalogIdentity::validPreserved).orEmpty() + page.artistName).distinct())
    }
    private val pagesByID = registryEntries.associateBy { it.id }
    private val idsByName = buildMap<String, MutableSet<String>> {
        registryEntries.forEach { entry -> entry.names.forEach { name ->
            val key = ArtistCatalogIdentity.key(name)
            if (key.isNotEmpty()) getOrPut(key) { linkedSetOf() }.add(entry.id)
        } }
    }
    private fun resolve(credit: String): Entry? = idsByName[ArtistCatalogIdentity.key(credit)]?.singleOrNull()?.let(pagesByID::get)
    private val searchableNames = registryEntries.associate { entry ->
        entry.id to entry.names.filter { resolve(it)?.id == entry.id }
    }
    private fun title(entry: Entry, fallback: String = ""): String {
        if (resolve(entry.title)?.id == entry.id) return entry.title
        val unique = entry.names.firstOrNull { resolve(it)?.id == entry.id }
        return unique?.let { "${entry.title} · $it" } ?: fallback.ifEmpty { entry.id }
    }

    fun selectionID(artist: String, pageID: String = ""): String = when {
        pageID.isNotEmpty() -> "page:$pageID"
        artist.isEmpty() -> ""
        else -> resolve(artist)?.let { "page:${it.id}" } ?: "credit:$artist"
    }

    fun options(credits: List<String>, artist: String = "", pageID: String = ""): List<Option> {
        val options = linkedMapOf<String, Option>()
        credits.filter { it.isNotEmpty() }.distinct().sorted().forEach { credit ->
            val entry = resolve(credit)
            val option = entry?.let { Option("page:${it.id}", title(it), it.title, it.id) }
                ?: Option("credit:$credit", credit, credit, "")
            options.putIfAbsent(option.id, option)
        }
        val selectedID = selectionID(artist, pageID)
        if (selectedID.isNotEmpty() && selectedID !in options) {
            val entry = if (pageID.isNotEmpty()) pagesByID[pageID] else resolve(artist)
            options[selectedID] = Option(selectedID, entry?.let { title(it, artist) } ?: artist.ifEmpty { pageID },
                entry?.title ?: artist, pageID.ifEmpty { entry?.id.orEmpty() })
        }
        return options.values.sortedWith(compareBy<Option> { VideoCatalogSearchText.fold(it.title) }.thenBy { it.id })
    }

    fun matches(credits: List<String>, artist: String = "", pageID: String = ""): Boolean {
        if (pageID.isNotEmpty()) return pageID in pagesByID && credits.any { resolve(it)?.id == pageID }
        if (artist.isEmpty()) return true
        val selected = resolve(artist)
        if (selected != null) return credits.any { resolve(it)?.id == selected.id }
        val raw = VideoCatalogSearchText.fold(artist)
        return credits.any { VideoCatalogSearchText.fold(it) == raw }
    }

    fun searchNames(credits: List<String>): List<String> = credits.flatMap { credit ->
        val entry = resolve(credit) ?: return@flatMap emptyList()
        searchableNames[entry.id].orEmpty()
    }.distinct()
}
