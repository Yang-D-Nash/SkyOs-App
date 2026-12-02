package com.nash.skyos.ui.model

import com.nash.skyos.data.ArtistPageBrand
import com.nash.skyos.data.ArtistPageUi
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/** Tests loaded metadata only; no providers, SDK parsing, players, requests or server state. */
class VideoCatalogQueryTest {
    private val renamed = ArtistPageUi("zweizwei-janno", ArtistPageBrand.Zweizwei, "New Name",
        catalogArtistNames = listOf("JANNO", "New Name"))
    private val index = VideoCatalogArtistIndex(listOf(renamed))

    @Test fun textCorpusContainsOldAndNewNamesProjectChannelNotesSongAndTitleWithWordwiseAnd() {
        val clip = video("clip", "Film", listOf("JANNO")).copy(projectName = "Project X", notes = "Bühne",
            catalogChannel = "Studio Channel", catalogSongTitle = "Song Title")
        assertTrue(VideoCatalogQuery(text = "new\u00A0name\tBUHNE Project Channel Song Film").matches(clip, index))
        assertTrue(VideoCatalogQuery(text = "JANNO").matches(clip.copy(catalogArtists = listOf("New Name")), index))
        assertFalse(VideoCatalogQuery(text = "New Missing").matches(clip, index))
        assertTrue(VideoCatalogQuery(text = "\t \n").matches(clip, index))
    }

    @Test fun everyFilterCombinesWithAndAndStableArtistIdMatchesRealCreditsOnly() {
        val clip = video("clip", "Film", listOf("JANNO")).copy(catalogChannel = "Studio", catalogFormat = "shorts",
            catalogCategory = "music", catalogSongId = "song:123")
        val query = VideoCatalogQuery("new name", "Studio", "shorts", "music", "New Name", "song:123", "zweizwei-janno")
        assertTrue(query.isActive)
        assertEquals(listOf(clip), query.results(listOf(clip), index))
        for (wrong in listOf(query.copy(text = "Missing"), query.copy(channel = "Other"), query.copy(format = "videos"),
            query.copy(category = "film"), query.copy(songID = "song:other"), query.copy(artistPageID = "other"))) {
            assertFalse(wrong.matches(clip, index))
        }
        assertFalse(VideoCatalogQuery().isActive)
        assertTrue(VideoCatalogQuery(artistPageID = "removed").isActive)
    }

    @Test fun explicitOtherCreditsPreventTitleInferenceButFactualTitleRemainsSearchable() {
        val explicit = video("clip", "JANNO - Performance", listOf("Adnan"))
        assertTrue(VideoCatalogQuery(text = "JANNO").matches(explicit, index))
        assertFalse(VideoCatalogQuery(artist = "JANNO").matches(explicit, index))
        assertFalse(VideoCatalogQuery(artist = "New Name", artistPageID = "zweizwei-janno").matches(explicit, index))
        assertEquals(listOf("Adnan"), VideoCatalogQuery.labels(explicit))
    }

    @Test fun missingMetadataUsesOnlyExistingCanonicalTitleWhitelistAndKnownProjectChannels() {
        val inferred = video("legacy", "JANNO - Song").copy(projectName = "Skydown")
        assertEquals(listOf("JANNO"), VideoCatalogQuery.labels(inferred))
        assertTrue(VideoCatalogQuery(artistPageID = "zweizwei-janno", channel = "Skydown").matches(inferred, index))
        assertEquals("", VideoCatalogQuery.channel(inferred.copy(projectName = "Some Client")))
        assertEquals("ZweiZwei", VideoCatalogQuery.channel(inferred.copy(projectName = "ZweiZwei")))
        assertEquals("Custom", VideoCatalogQuery.channel(inferred.copy(catalogChannel = "Custom")))
        assertTrue(VideoCatalogQuery.labels(video("custom", "New Name - Song")).isEmpty())
        assertTrue(VideoCatalogQuery.labels(video("partial", "preJANNOpost")).isEmpty())
        assertTrue(VideoCatalogQuery.labels(video("unicode-prefix", "ЖJANNO - Song")).isEmpty())
    }

    @Test fun ambiguousRawNamesStayFindableButNeverExpandToAnArbitraryRenamedArtist() {
        val other = ArtistPageUi("other", ArtistPageBrand.Zweizwei, "Other", catalogArtistNames = listOf("JANNO", "Other"))
        val ambiguous = VideoCatalogArtistIndex(listOf(renamed, other))
        val clip = video("clip", "Film", listOf("JANNO"))
        assertTrue(VideoCatalogQuery(text = "JANNO", artist = "JANNO").matches(clip, ambiguous))
        assertFalse(VideoCatalogQuery(text = "New Name").matches(clip, ambiguous))
        assertFalse(VideoCatalogQuery(artistPageID = "zweizwei-janno").matches(clip, ambiguous))
    }

    @Test fun globalTextFoldPreservesPunctuationAndSharpSWithoutChangingOtherSearchConsumers() {
        for (separator in listOf(0x9, 0xA, 0x85, 0xA0, 0x1680, 0x2009, 0x2028, 0x202F, 0x205F, 0x3000)) {
            assertTrue(VideoCatalogSearchText.matches("alpha${separator.toChar()}beta", "Alpha Beta"))
        }
        assertFalse(VideoCatalogSearchText.matches("alpha${0x1C.toChar()}beta", "Alpha Beta"))
        assertTrue(VideoCatalogSearchText.matches("CAFE\u00A0live", "Café — LIVE"))
        assertTrue(VideoCatalogSearchText.matches("New\tName", "Name first, New later"))
        assertFalse(VideoCatalogSearchText.matches("Foo-Bar", "Foo Bar"))
        assertFalse(VideoCatalogSearchText.matches("strasse", "Straße"))
        assertEquals("cafe", VideoCatalogSearchText.fold("Caf\u0065\u0301"))
    }

    private fun video(id: String, title: String, artists: List<String> = emptyList()) = VideoHubItem(
        id, title, "", "", "", "", "", "", "", "", "", true, false, createdAtMillis = 1, catalogArtists = artists)
}
