package com.nash.skyos.data

/** Pure resolution of the currently loaded public pages. Ambiguous credits never choose the first page. */
object ArtistPageCatalog {
    fun names(page: ArtistPageUi) = ArtistCatalogIdentity.names(page.artistName, page.catalogArtistNames)
    fun lookupName(page: ArtistPageUi) = ArtistCatalogIdentity.lookupName(page.artistName, page.catalogArtistNames)
    private fun matching(pages: List<ArtistPageUi>, credit: String) = pages.filter {
        !it.isPlaceholder && ArtistCatalogIdentity.matches(credit, it.artistName, it.catalogArtistNames)
    }.distinctBy { it.slug }
    fun providerLookup(pages: List<ArtistPageUi>, artist: String): Result<String> {
        val matches = matching(pages, artist)
        if (matches.size > 1) return Result.failure(IllegalStateException("Diese Artist-Zuordnung ist nicht eindeutig. Bitte den Katalog prüfen."))
        if (matches.isEmpty() && !ArtistCatalogIdentity.isSeed(artist))
            return Result.failure(IllegalStateException("Diese Artist-Seite ist nicht mehr im geladenen Katalog verfügbar."))
        val lookup = matches.singleOrNull()?.let(::lookupName) ?: artist
        if (matching(pages, lookup).size > 1)
            return Result.failure(IllegalStateException("Diese ursprüngliche Artist-Zuordnung ist nicht eindeutig. Bitte den Katalog prüfen."))
        return Result.success(lookup)
    }
    fun providerLookupForPage(pages: List<ArtistPageUi>, pageID: String): Result<String> {
        val page = pages.singleOrNull { !it.isPlaceholder && it.slug == pageID }
            ?: return Result.failure(IllegalStateException("Diese Artist-Seite ist nicht mehr im geladenen Katalog verfügbar."))
        val lookup = lookupName(page)
        if (matching(pages, lookup).singleOrNull()?.slug != pageID)
            return Result.failure(IllegalStateException("Diese ursprüngliche Artist-Zuordnung ist nicht eindeutig. Bitte den Katalog prüfen."))
        return Result.success(lookup)
    }
    fun creditBelongsTo(pages: List<ArtistPageUi>, credit: String, artist: String, preserved: List<String>, targetPageID: String? = null): Boolean {
        val targets = if (targetPageID != null) pages.filter { !it.isPlaceholder && it.slug == targetPageID } else matching(pages, artist)
        val credits = matching(pages, credit)
        if (targets.size > 1 || credits.size > 1) return false
        if (targetPageID != null && targets.isEmpty()) return false
        if (targets.isEmpty() && !ArtistCatalogIdentity.isSeed(artist)) return false
        if (credits.size == 1) return targets.singleOrNull()?.slug == credits.single().slug
        return ArtistCatalogIdentity.matches(credit, artist, preserved)
    }
    fun resolve(pages: List<ArtistPageUi>, credit: String, brand: ArtistPageBrand? = null): ArtistPageUi? {
        val candidates = pages.filter { !it.isPlaceholder && (brand == null || it.brand == brand) }.distinctBy { it.slug }
        return ArtistCatalogIdentity.matchingIndex(credit, candidates.map(::names))?.let(candidates::get)
    }
    fun options(pages: List<ArtistPageUi>, seeds: List<String>): List<String> {
        val result = linkedMapOf<String, String>()
        val loaded = pages.filter { !it.isPlaceholder }.distinctBy { it.slug }
        for (seed in seeds) {
            val matches = loaded.filter { ArtistCatalogIdentity.matches(seed, it.artistName, it.catalogArtistNames) }
            if (matches.isEmpty()) result.putIfAbsent("seed:${ArtistCatalogIdentity.key(seed)}", seed)
            else if (matches.size == 1) result[matches.single().slug] = matches.single().artistName
        }
        loaded.sortedBy { it.artistName.lowercase() }.forEach { result.putIfAbsent(it.slug, it.artistName) }
        return result.values.filter { matching(loaded, it).size <= 1 }.distinctBy(ArtistCatalogIdentity::key)
    }
}
