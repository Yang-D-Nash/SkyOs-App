package com.nash.skyos.ui.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class MusicCatalogEntryDecisionTest {
    private fun resolve(request: String?, selected: String = "JANNO", revision: Long = 2L, handled: Long = 1L) =
        MusicCatalogEntryDecision.resolve(request, selected, revision, handled) {
            musicArtistKey(canonicalZweizweiArtistName(it))
        }

    @Test fun blankRequestDoesNotConsumeRevisionOrResolveAnIdentity() {
        for (request in listOf(null, "", " \n\t ")) {
            var identityCalls = 0
            val decision = MusicCatalogEntryDecision.resolve(request, "JANNO", 9L, 3L) {
                identityCalls++
                it
            }
            assertNull(decision)
            assertEquals(0, identityCalls)
        }
    }

    @Test fun newRequestForSameArtistResetsContextWithoutSelectingAgain() {
        val decision = requireNotNull(resolve(" JANNO "))
        assertEquals("JANNO", decision.requestedArtist)
        assertFalse(decision.shouldSelectArtist)
        assertTrue(decision.shouldResetContext)
        assertEquals(2L, decision.handledRevision)
    }

    @Test fun newRequestForDifferentArtistSelectsAndResets() {
        val decision = requireNotNull(resolve("Adnan"))
        assertTrue(decision.shouldSelectArtist)
        assertTrue(decision.shouldResetContext)
    }

    @Test fun normalReturnToDifferentArtistDoesNotResetSearchOrViewport() {
        val decision = requireNotNull(resolve("Adnan", revision = 5L, handled = 5L))
        assertTrue(decision.shouldSelectArtist)
        assertFalse(decision.shouldResetContext)
        assertEquals(5L, decision.handledRevision)
    }

    @Test fun knownRosterAliasUsesProductionCanonicalIdentity() {
        val decision = requireNotNull(resolve(" MAVE ", selected = "MAVE040"))
        assertFalse(decision.shouldSelectArtist)
        assertTrue(decision.shouldResetContext)
        assertEquals("MAVE", decision.requestedArtist)
    }

    @Test fun repeatedConsumedRequestHasNoNewSelectionOrContextReset() {
        val first = requireNotNull(resolve("JANNO"))
        val repeated = requireNotNull(resolve("JANNO", handled = first.handledRevision))
        assertFalse(repeated.shouldSelectArtist)
        assertFalse(repeated.shouldResetContext)
    }

    @Test fun zeroRevisionIsValidAndComparedRatherThanTreatedAsMissing() {
        val sameRevision = requireNotNull(resolve("JANNO", revision = 0L, handled = 0L))
        val changedRevision = requireNotNull(resolve("JANNO", revision = 0L, handled = 7L))
        assertFalse(sameRevision.shouldResetContext)
        assertTrue(changedRevision.shouldResetContext)
        assertEquals(0L, changedRevision.handledRevision)
    }
}
