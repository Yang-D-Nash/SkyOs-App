package com.nash.skyos.ui.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class VideoHubSelectionDecisionTest {
    private fun resolve(selected: String? = "chosen", missing: Boolean = false,
        request: String? = null, handled: Boolean = true, autoplay: Boolean = true,
        ids: List<String> = listOf("other"), authoritative: Boolean = true) =
        VideoHubSelectionDecision.resolve(selected, missing, request, handled, autoplay, ids, ids.firstOrNull(), authoritative)

    @Test fun initialDefaultNeverAutoplaysAndEmptyCatalogHasNoSubstitute() {
        assertNull(resolve(null, ids = emptyList()).selectedId)
        val first = resolve(null, ids = listOf("first", "next"))
        assertEquals("first", first.selectedId)
        assertFalse(first.shouldAutoplayInitialSelection)
    }

    @Test fun reorderDoesNotReplaceSelection() {
        val decision = resolve(ids = listOf("other", "chosen"))
        assertEquals("chosen", decision.selectedId)
        assertFalse(decision.isUnavailable)
    }

    @Test fun cacheAbsenceIsNotConfirmedRemovalAndNeverSelectsOtherClip() {
        for (ids in listOf(emptyList(), listOf("other"))) {
            val cached = resolve(ids = ids, authoritative = false)
            assertEquals("chosen", cached.selectedId)
            assertFalse(cached.isUnavailable)
            val confirmed = resolve(ids = ids)
            assertEquals("chosen", confirmed.selectedId)
            assertTrue(confirmed.isUnavailable)
            assertFalse(confirmed.shouldAutoplayInitialSelection)
        }
    }

    @Test fun staleCacheCannotUndoConfirmedRemoval() {
        assertTrue(resolve(missing = true, ids = listOf("chosen"), authoritative = false).isUnavailable)
        assertFalse(resolve(missing = true, ids = listOf("chosen")).isUnavailable)
    }

    @Test fun initialDeepLinkWaitsForConfirmationAndAutoplaysAtMostOnce() {
        val cached = resolve(null, request = " requested ", handled = false,
            ids = listOf("other", "requested"), authoritative = false)
        assertEquals("requested", cached.selectedId)
        assertFalse(cached.handledInitialSelection)
        assertFalse(cached.shouldAutoplayInitialSelection)
        val confirmed = resolve(cached.selectedId, request = "requested", handled = false, ids = listOf("requested"))
        assertTrue(confirmed.handledInitialSelection)
        assertTrue(confirmed.shouldAutoplayInitialSelection)
        assertFalse(resolve(confirmed.selectedId, request = "requested", ids = listOf("requested")).shouldAutoplayInitialSelection)
    }

    @Test fun missingDeepLinkDoesNotBecomeFirstOtherClipOrAutoplayAfterLaterReappearance() {
        val missing = resolve(null, request = "requested", handled = false)
        assertEquals("requested", missing.selectedId)
        assertTrue(missing.isUnavailable)
        assertTrue(missing.handledInitialSelection)
        assertFalse(missing.shouldAutoplayInitialSelection)
        assertFalse(resolve("requested", missing = true, request = "requested", ids = listOf("requested")).shouldAutoplayInitialSelection)
    }

    @Test fun blankRequestAndExplicitAutoplayOptOutArePreserved() {
        for (request in listOf(null, "", " \n ")) {
            assertEquals("other", resolve(null, request = request, handled = false).selectedId)
        }
        assertFalse(resolve(null, request = "requested", handled = false, autoplay = false,
            ids = listOf("requested")).shouldAutoplayInitialSelection)
    }
}
