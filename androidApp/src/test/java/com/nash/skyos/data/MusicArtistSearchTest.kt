package com.nash.skyos.data

import org.junit.Assert.assertEquals
import org.junit.Test

class MusicArtistSearchTest {
    @Test fun searchPreservesOrderAndHandlesAccentsAndWhitespace() {
        val artists = listOf("JANNO", "MAVE040", "Beyoncé", "Yang D. Nash")
        assertEquals(artists, MusicArtistSearch.filter(artists, "  "))
        assertEquals(listOf("Beyoncé"), MusicArtistSearch.filter(artists, "BEYONCE"))
        assertEquals(listOf("Yang D. Nash"), MusicArtistSearch.filter(artists, "Yang  D."))
        assertEquals(emptyList<String>(), MusicArtistSearch.filter(artists, "not found"))
    }
}
