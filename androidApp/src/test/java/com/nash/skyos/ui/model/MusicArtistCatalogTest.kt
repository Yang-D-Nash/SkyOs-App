package com.nash.skyos.ui.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Test

class MusicArtistCatalogTest {
    @Test
    fun keepsExistingArtistsAndDeduplicatesDanguAlias() {
        val merged = mergeZweizweiMusicArtists(listOf("Dangu61", "Dangu", "New Artist"))

        assertEquals(
            listOf(
                "JANNO",
                "MAVE040",
                "Tangajoe007",
                "Dangu",
                "Yang D. Nash",
                "ThaDude",
                "New Artist",
            ),
            merged,
        )
        assertEquals(1, merged.count { it == "Dangu" })
        assertFalse(merged.contains("Dangu61"))
    }
}
