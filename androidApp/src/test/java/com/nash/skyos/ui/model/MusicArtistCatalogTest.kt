package com.nash.skyos.ui.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Test

class MusicArtistCatalogTest {
    @Test
    fun keepsExistingArtistsAndDeduplicatesDanguAlias() {
        val merged = mergeZweizweiMusicArtists(
            listOf("Janno", "MAVE", "Tangajoe", "Dangu61", "Dangu", "Y.D. Nash", "thadude", "New Artist"),
        )

        assertEquals(
            listOf(
                "JANNO",
                "MAVE040",
                "Tangajoe007",
                "Dangu",
                "Yang D. Nash",
                "ThaDude",
                "Adnan",
                "J3r-ry",
                "New Artist",
            ),
            merged,
        )
        assertEquals(1, merged.count { it == "Dangu" })
        assertFalse(merged.contains("Dangu61"))
        assertFalse(merged.contains("MAVE"))
        assertFalse(merged.contains("Tangajoe"))
        assertFalse(merged.contains("Y.D. Nash"))
    }

    @Test
    fun resolvesAllPublicArtistAliases() {
        assertEquals("JANNO", canonicalZweizweiArtistName("Janno"))
        assertEquals("MAVE040", canonicalZweizweiArtistName("MAVE"))
        assertEquals("Tangajoe007", canonicalZweizweiArtistName("Tangajoe"))
        assertEquals("Dangu", canonicalZweizweiArtistName("Dangu61"))
        assertEquals("Yang D. Nash", canonicalZweizweiArtistName("Y.D. Nash"))
        assertEquals("ThaDude", canonicalZweizweiArtistName("thadude"))
    }
}
