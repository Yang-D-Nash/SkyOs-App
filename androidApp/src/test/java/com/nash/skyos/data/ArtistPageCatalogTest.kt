package com.nash.skyos.data

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class ArtistPageCatalogTest {
    private fun page(id: String = "zweizwei-original", name: String = "Current", history: List<String> = listOf("Original", "Current")) =
        ArtistPageUi(id, ArtistPageBrand.Zweizwei, name, catalogArtistNames = history)

    @Test fun originalCreditResolvesSameStablePageAndOriginalProviderAfterRepeatedRename() {
        val page = page(name = "Final", history = listOf("Original", "Current", "Final"))
        for (credit in listOf("Original", "Current", "Final")) {
            assertEquals(page.slug, ArtistPageCatalog.resolve(listOf(page), credit)?.slug)
            assertEquals("Original", ArtistPageCatalog.providerLookup(listOf(page), credit).getOrThrow())
            assertTrue(ArtistPageCatalog.creditBelongsTo(listOf(page), credit, "Final", page.catalogArtistNames))
        }
    }

    @Test fun oldDefaultSeedsAreSuppressedWithoutRemovingUnrelatedSeedsOrCustomArtists() {
        val renamed = page(history = listOf("JANNO", "Current"))
        val custom = page("zweizwei-custom", "Custom", emptyList())
        assertEquals(listOf("Current", "Unrelated", "Custom"),
            ArtistPageCatalog.options(listOf(renamed, custom), listOf("JANNO", "Unrelated")))
    }

    @Test fun ambiguousCreditsFailClosedForNavigationProviderAndAttachment() {
        val first = page()
        val second = page("zweizwei-other", "Other", listOf("Original", "Other"))
        val pages = listOf(first, second)
        assertNull(ArtistPageCatalog.resolve(pages, "Original"))
        assertTrue(ArtistPageCatalog.providerLookup(pages, "Original").isFailure)
        assertTrue(ArtistPageCatalog.providerLookup(pages, "Current").isFailure)
        assertFalse(ArtistPageCatalog.creditBelongsTo(pages, "Original", "Current", first.catalogArtistNames))
        assertTrue(ArtistPageCatalog.creditBelongsTo(pages, "Current", "Current", first.catalogArtistNames))
        assertFalse(ArtistPageCatalog.creditBelongsTo(pages, "Other", "Current", first.catalogArtistNames))
        val duplicate = second.copy(artistName = "Current", catalogArtistNames = listOf("Other", "Current"))
        assertTrue(ArtistPageCatalog.options(listOf(first, duplicate), listOf("Current")).isEmpty())
    }

    @Test fun onlyCanonicalMissingSeedsKeepFallbackAndRemovedCustomPagesFailClosed() {
        val saved = page()
        val placeholder = page("zweizwei-draft", "Unrelated", emptyList()).copy(isPlaceholder = true)
        assertNull(ArtistPageCatalog.resolve(listOf(saved, placeholder), "Unrelated"))
        assertTrue(ArtistPageCatalog.providerLookup(listOf(saved), "Unrelated").isFailure)
        assertEquals("JANNO", ArtistPageCatalog.providerLookup(listOf(saved), "JANNO").getOrThrow())
        assertFalse(ArtistPageCatalog.creditBelongsTo(listOf(saved), "Original", "Unrelated", emptyList()))
        assertFalse(ArtistPageCatalog.creditBelongsTo(emptyList(), "Unrelated", "Unrelated", emptyList()))
    }

    @Test fun acceptedStablePageUsesItsUniqueOriginalLookupDespiteASharedCurrentLabel() {
        val first = page("first", "Twin", listOf("Original One", "Twin"))
        val other = page("second", "Twin", listOf("Original Two", "Twin"))
        assertTrue(ArtistPageCatalog.providerLookup(listOf(first, other), "Twin").isFailure)
        assertEquals("Original One", ArtistPageCatalog.providerLookupForPage(listOf(first, other), "first").getOrThrow())
        assertTrue(ArtistPageCatalog.creditBelongsTo(listOf(first, other), "Original One", "Twin", first.catalogArtistNames, "first"))
        assertFalse(ArtistPageCatalog.creditBelongsTo(listOf(first, other), "Twin", "Twin", first.catalogArtistNames, "first"))
        assertTrue(ArtistPageCatalog.providerLookupForPage(emptyList(), "first").isFailure)
    }
}
