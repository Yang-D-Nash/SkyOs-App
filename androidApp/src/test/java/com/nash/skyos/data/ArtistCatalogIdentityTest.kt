package com.nash.skyos.data

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertSame
import org.junit.Assert.assertTrue
import org.junit.Assert.fail
import org.junit.Test

class ArtistCatalogIdentityTest {
    @Test fun regularLegacySaveAddsNoSchemaAndRenamesKeepOriginalLookup() {
        assertNull(ArtistCatalogIdentity.preserving("JANNO", null, "JANNO"))
        val first = ArtistCatalogIdentity.preserving("JANNO", null, "New Name")!!
        val second = ArtistCatalogIdentity.preserving("New Name", first, "Final Name")!!
        assertEquals(listOf("JANNO", "New Name", "Final Name"), second)
        assertEquals("JANNO", ArtistCatalogIdentity.lookupName("Final Name", second))
        for (name in second) assertTrue(ArtistCatalogIdentity.matches(name, "Final Name", second))
        assertEquals(second, ArtistCatalogIdentity.preserving("Final Name", second, "JANNO"))
    }

    @Test fun canonicalAliasAdditionsDeduplicateWithoutRewritingRawPrefix() {
        val raw = listOf("MAVE", "MAVE040", "New Name")
        assertEquals(raw, ArtistCatalogIdentity.preserving("New Name", raw, "Mave040"))
        assertEquals(listOf("MAVE", "New Name"), ArtistCatalogIdentity.names("Mave040", raw))
        assertEquals("MAVE", ArtistCatalogIdentity.lookupName("New Name", raw))
        assertEquals(listOf("Dangu", "Next"), ArtistCatalogIdentity.preserving(" Dangu ", null, " Next "))
    }

    @Test fun unicodeCanonicalKeysAndKnownAliasesAreStableButDoNotGuessDistinctNames() {
        for ((a, b) in listOf("Dangu61" to "Dangu", "Y.D. Nash" to "Yang D. Nash", "NICMA" to "NICMA MUSIC",
            "Tangajoe" to "Tangajoe007", "Étoile" to "E\u0301TOILE")) assertEquals(ArtistCatalogIdentity.key(a), ArtistCatalogIdentity.key(b))
        assertNotEquals(ArtistCatalogIdentity.key("Straße"), ArtistCatalogIdentity.key("Strasse"))
        assertEquals("𐐨", ArtistCatalogIdentity.key("𐐀"))
    }

    @Test fun malformedHistoryNeverBecomesAProviderOrCreditAlias() {
        for (raw in listOf(null, "Artist", emptyList<String>(), listOf(""), listOf(" padded "),
            listOf("Same", "Same"), listOf("---"), listOf("x".repeat(65)), listOf(42))) {
            assertFalse(ArtistCatalogIdentity.validPreserved(raw))
        }
        assertEquals(listOf("Current"), ArtistCatalogIdentity.names("Current", listOf(" padded ")))
        assertEquals("Current", ArtistCatalogIdentity.lookupName("Current", listOf(" padded ")))
        rejected { ArtistCatalogIdentity.preserving("A", emptyList(), "B") }
        rejected { ArtistCatalogIdentity.preserving("Same", emptyList(), "Same") }
        rejected { ArtistCatalogIdentity.preserving("Same", listOf(" padded "), "Same") }
    }

    @Test fun boundedHistoryRejectsOverflowWithoutTruncationAndCountsUtf16Units() {
        val history = (1..12).map { "Artist $it" }
        assertEquals(history, ArtistCatalogIdentity.preserving("Artist 12", history, "Artist 1"))
        try { ArtistCatalogIdentity.preserving("Artist 12", history, "Artist 13"); fail("Must reject overflow") }
        catch (error: ArtistCatalogIdentityFailure) { assertSame(ArtistCatalogIdentityFailure.Full, error) }
        assertEquals(12, history.size)
        assertTrue(ArtistCatalogIdentity.validPreserved(listOf("𐐀".repeat(32))))
        assertFalse(ArtistCatalogIdentity.validPreserved(listOf("𐐀".repeat(33))))
    }

    @Test fun creditResolutionRejectsAllAmbiguousAliasMatches() {
        assertNull(ArtistCatalogIdentity.matchingIndex("Old", listOf(listOf("Old", "First"), listOf("OLD", "Other"))))
        assertEquals(0, ArtistCatalogIdentity.matchingIndex("Old", listOf(listOf("Old", "New"), listOf("Different"))))
        assertNull(ArtistCatalogIdentity.matchingIndex("---", listOf(listOf("---"))))
    }

    private fun rejected(block: () -> Unit) {
        try { block(); fail("Expected invalid history") }
        catch (error: ArtistCatalogIdentityFailure) { assertSame(ArtistCatalogIdentityFailure.Invalid, error) }
    }
}
