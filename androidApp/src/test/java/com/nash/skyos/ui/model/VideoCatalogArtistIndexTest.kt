package com.nash.skyos.ui.model

import com.nash.skyos.data.ArtistPageBrand
import com.nash.skyos.data.ArtistPageUi
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class VideoCatalogArtistIndexTest {
    private fun page(id: String = "zweizwei-janno", name: String = "New Name", history: List<String> = listOf("JANNO", "New Name")) =
        ArtistPageUi(id, ArtistPageBrand.Zweizwei, name, catalogArtistNames = history)

    @Test fun renamedCreditsShareOneStableOptionAndSearchKeepsEverySafeLiteralName() {
        val index = VideoCatalogArtistIndex(listOf(page(history = listOf("JANNO", "Previous", "New Name"))))
        val options = index.options(listOf("JANNO", "Previous", "New Name"))
        assertEquals(1, options.size)
        assertEquals(VideoCatalogArtistIndex.Option("page:zweizwei-janno", "New Name", "New Name", "zweizwei-janno"), options.single())
        assertEquals("page:zweizwei-janno", index.selectionID("Previous"))
        assertTrue(index.matches(listOf("JANNO"), artist = "New Name"))
        assertTrue(index.matches(listOf("New Name"), artist = "JANNO"))
        assertEquals(listOf("JANNO", "Previous", "New Name"), index.searchNames(listOf("JANNO")))
    }

    @Test fun ambiguousAliasesRemainRawWithoutUnsafeExpansionOrGuessedPage() {
        val first = page("first", "First", listOf("Shared", "First"))
        val second = page("second", "Second", listOf("Shared", "Second"))
        val index = VideoCatalogArtistIndex(listOf(first, second))
        assertEquals("credit:Shared", index.selectionID("Shared"))
        assertTrue(index.searchNames(listOf("Shared")).isEmpty())
        assertEquals(listOf("First"), index.searchNames(listOf("First")))
        assertFalse(index.matches(listOf("Shared"), pageID = "first"))
        assertFalse(index.matches(listOf("Shared"), artist = "First"))
        assertTrue(index.matches(listOf("SHARED"), artist = "Shared"))
        assertEquals("credit:Shared", index.options(listOf("Shared")).single().id)
    }

    @Test fun sameDisplayNameUsesUniqueOriginalCreditsToDisambiguateSafePageOptions() {
        val index = VideoCatalogArtistIndex(listOf(page("first", "Shared", listOf("Original A", "Shared")),
            page("second", "Shared", listOf("Original B", "Shared"))))
        val options = index.options(listOf("Original A", "Original B"))
        assertEquals(listOf("Shared · Original A", "Shared · Original B"), options.map { it.title })
        assertEquals(listOf("first", "second"), options.map { it.pageID })
        assertTrue(index.matches(listOf("Original A"), artist = "Shared", pageID = "first"))
        assertFalse(index.matches(listOf("Shared"), artist = "Shared", pageID = "first"))
    }

    @Test fun returnedSelectionsRemainVisibleWhenCreditsDisappearOrPageWasRemoved() {
        val loaded = VideoCatalogArtistIndex(listOf(page()))
        val returned = loaded.options(emptyList(), artist = "JANNO", pageID = "zweizwei-janno").single()
        assertEquals("New Name", returned.title)
        assertEquals("page:zweizwei-janno", returned.id)
        val removed = VideoCatalogArtistIndex(emptyList())
        val missing = removed.options(emptyList(), artist = "New Name", pageID = "zweizwei-janno").single()
        assertEquals("New Name", missing.title)
        assertEquals("zweizwei-janno", missing.pageID)
        assertFalse(removed.matches(listOf("New Name"), artist = "New Name", pageID = "zweizwei-janno"))
        assertEquals("credit:Raw Removed", removed.options(emptyList(), artist = "Raw Removed").single().id)
    }

    @Test fun explicitIdSurvivesFurtherRenameWithoutRebindingToAnotherPageAfterRemoval() {
        val renamed = VideoCatalogArtistIndex(listOf(page(name = "Final", history = listOf("JANNO", "New Name", "Final"))))
        assertEquals("page:zweizwei-janno", renamed.selectionID("New Name", "zweizwei-janno"))
        assertEquals("Final", renamed.options(listOf("JANNO"), "New Name", "zweizwei-janno").single().title)
        assertTrue(renamed.matches(listOf("JANNO"), "New Name", "zweizwei-janno"))
        val replacement = VideoCatalogArtistIndex(listOf(page(id = "replacement")))
        assertFalse(replacement.matches(listOf("JANNO"), "New Name", "zweizwei-janno"))
    }

    @Test fun reservedPrefixRawCreditsAreNeverDecodedAsStableIdsAndRawEqualityIsNotIdentityGuessing() {
        val index = VideoCatalogArtistIndex(listOf(page()))
        assertEquals("credit:page:zweizwei-janno", index.selectionID("page:zweizwei-janno"))
        assertEquals("credit:credit:JANNO", index.selectionID("credit:JANNO"))
        assertTrue(index.matches(listOf("page:zweizwei-janno"), artist = "page:zweizwei-janno"))
        assertFalse(index.matches(listOf("JANNO"), artist = "page:zweizwei-janno"))
        assertTrue(index.matches(listOf("Beyoncé"), artist = "BEYONCE"))
        assertFalse(index.matches(listOf("Foo-Bar"), artist = "Foo Bar"))
        assertFalse(index.matches(listOf("Straße"), artist = "Strasse"))
    }

    @Test fun malformedHistoryAndPlaceholdersDoNotClaimAliasesButCurrentSavedNameStillWorks() {
        val malformed = page(history = listOf(" Old "))
        val draft = page("draft", "Draft", listOf("JANNO", "Draft")).copy(isPlaceholder = true)
        val index = VideoCatalogArtistIndex(listOf(malformed, draft))
        assertEquals("credit:JANNO", index.selectionID("JANNO"))
        assertEquals("page:zweizwei-janno", index.selectionID("New Name"))
        assertTrue(index.searchNames(listOf(" Old ")).isEmpty())
    }

    @Test fun cosmeticAliasesRemainDistinctLiteralSearchWordsButOneOption() {
        val index = VideoCatalogArtistIndex(listOf(page(name = "Foo Bar", history = listOf("Foo-Bar"))))
        assertEquals(listOf("Foo-Bar", "Foo Bar"), index.searchNames(listOf("Foo-Bar")))
        assertEquals(1, index.options(listOf("Foo-Bar", "Foo Bar")).size)
    }
}
