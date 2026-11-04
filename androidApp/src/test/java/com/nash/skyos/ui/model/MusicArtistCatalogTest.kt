package com.nash.skyos.ui.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import com.nash.skyos.data.ArtistPageBrand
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
                "NICMA MUSIC",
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
        assertEquals("NICMA MUSIC", canonicalZweizweiArtistName("Nicma"))
        assertEquals("NICMA MUSIC", canonicalZweizweiArtistName("nicma music"))
    }

    @Test
    fun nicmaAliasesKeepOneCatalogEntryAndTheirExistingDedicatedIdentity() {
        val merged = mergeZweizweiMusicArtists(listOf("NICMA", "Nicma Music", "NICMA MUSIC"))
        assertEquals(1, merged.count { it == "NICMA MUSIC" })
        assertFalse(merged.contains("NICMA"))
        assertEquals(ArtistPageBrand.Nicma, musicCatalogArtistPageBrand("Nicma"))
        assertEquals(ArtistPageBrand.Nicma, musicCatalogArtistPageBrand("NICMA MUSIC"))
        assertEquals("https://open.spotify.com/artist/0OoRIo7pJjtLgg3qyf1oDS",
            canonicalSpotifyArtistUrlForMusicArtist("NICMA MUSIC"))
        assertEquals("https://open.spotify.com/artist/0OoRIo7pJjtLgg3qyf1oDS",
            canonicalSpotifyArtistUrlForMusicArtist("NICMA"))
    }
}
