package com.nash.skyos.ui.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class AiConversationSessionWindowTest {
    private fun items(count: Int) = (1..count).map { AiConversationSessionWindow.Item("id-$it", "Session $it") }

    @Test fun loadedWindowBoundariesUseEightRowsWithoutReordering() {
        for ((count, pages) in listOf(0 to 0, 8 to 1, 9 to 2, 17 to 3)) {
            val loaded = items(count)
            val first = AiConversationSessionWindow(loaded, requestedPage = -10)
            assertEquals(pages, first.pageCount)
            assertEquals(count, first.resultCount)
            assertEquals(0, first.currentPage)
            assertEquals(loaded.take(8).map { it.id }, first.visibleIDs)
            val last = AiConversationSessionWindow(loaded, requestedPage = Int.MAX_VALUE)
            assertEquals((pages - 1).coerceAtLeast(0), last.currentPage)
            assertEquals(loaded.drop(last.currentPage * 8).map { it.id }, last.visibleIDs)
        }
    }

    @Test fun removedLastPageAndEmptyFilterClampSafely() {
        val state = AiConversationSessionWindowState("A:1").movingTo(2)
        assertEquals(listOf("id-17"), AiConversationSessionWindow(items(17), requestedPage = state.page).visibleIDs)
        val removed = AiConversationSessionWindow(items(16), requestedPage = state.page)
        assertEquals(1, removed.currentPage)
        assertEquals((9..16).map { "id-$it" }, removed.visibleIDs)
        assertEquals(1, state.clampedTo(removed).page)
        val none = AiConversationSessionWindow(items(17), "absent", state.page)
        assertEquals(0, none.currentPage)
        assertEquals(0, none.pageCount)
        assertEquals(0, none.resultCount)
        assertTrue(none.visibleIDs.isEmpty())
        assertEquals(0, state.clampedTo(none).page)
    }

    @Test fun editingQueryResetsPageAndPreservesIdentity() {
        val state = AiConversationSessionWindowState("A:1").movingTo(2).searching("same")
        val loaded = listOf(AiConversationSessionWindow.Item("first", "Same"), AiConversationSessionWindow.Item("second", "Same"))
        assertEquals(0, state.page)
        assertEquals("same", state.query)
        assertEquals(listOf("first", "second"), AiConversationSessionWindow(loaded, state.query, state.page).visibleIDs)
        assertEquals(0, state.movingTo(-4).page)
    }

    @Test fun foldedSearchIgnoresCaseWhitespaceAndLatinDiacritics() {
        val loaded = listOf(AiConversationSessionWindow.Item("cafe", "Café"), AiConversationSessionWindow.Item("street", "Straße"),
            AiConversationSessionWindow.Item("resume", "Re\u0301sume\u0301"), AiConversationSessionWindow.Item("unit", "ÅNGSTRÖM"))
        for ((query, id) in listOf(" \tCAFE\u0301\n" to "cafe", "STRASSE" to "street", "résumé" to "resume", "angstrom" to "unit")) {
            assertEquals(listOf(id), AiConversationSessionWindow(loaded, query).visibleIDs)
        }
        assertEquals(4, AiConversationSessionWindow(loaded, " \n\t").resultCount)
    }

    @Test fun contextEpochChangesResetLocalPresentationState() {
        val a1 = AiConversationSessionWindowState("A:1").searching("private").movingTo(2)
        assertEquals(a1, a1.scopedTo("A:1"))
        val b2 = a1.scopedTo("B:2")
        assertEquals(AiConversationSessionWindowState("B:2"), b2)
        val a3 = b2.searching("other").movingTo(1).scopedTo("A:3")
        assertEquals(AiConversationSessionWindowState("A:3"), a3)
        assertEquals(AiConversationSessionWindowState("A:4"), a3.searching("again").movingTo(2).scopedTo("A:4"))
    }
}
