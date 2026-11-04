package com.nash.skyos.ui.viewmodel

import com.nash.skyos.data.ArtistPageBrand
import com.nash.skyos.data.ArtistPageUi
import com.nash.skyos.ui.model.VideoHubItem
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

/** In-memory metadata matching only: no service, network, player, Uri parsing or ViewModel construction. */
class ArtistVideoCatalogIdentityTest {
    @Test fun customArtistKeepsOldCreditsAndNewTitleInferredVideosAfterRename() {
        val page = ArtistPageUi("zweizwei-custom", ArtistPageBrand.Zweizwei, "New World",
            catalogArtistNames = listOf("Custom Original", "New World"))
        val videos = listOf(video("old", "Film", listOf("Custom Original")),
            video("new", "New World - Next Song"), video("other", "Another Artist - Song"))
        assertEquals(listOf("new", "old"), ArtistVideoCatalogViewModel.forArtist(videos, page.artistName,
            page.catalogArtistNames, listOf(page)).map { it.id })
    }

    @Test fun cosmeticSameKeyRenameStillMatchesTheNewExactTitleSpelling() {
        val page = ArtistPageUi("zweizwei-custom", ArtistPageBrand.Zweizwei, "Foo Bar",
            catalogArtistNames = listOf("Foo-Bar"))
        assertEquals(listOf("new"), ArtistVideoCatalogViewModel.forArtist(listOf(video("new", "Foo Bar - Song")),
            page.artistName, page.catalogArtistNames, listOf(page)).map { it.id })
    }

    @Test fun sharedOldAliasDoesNotAttachAnAmbiguousExplicitCreditOrTitleInference() {
        val first = ArtistPageUi("zweizwei-first", ArtistPageBrand.Zweizwei, "Current",
            catalogArtistNames = listOf("Old Credit", "Current"))
        val other = first.copy(slug = "zweizwei-other", artistName = "Other",
            catalogArtistNames = listOf("Old Credit", "Other"))
        val videos = listOf(video("explicit", "Film", listOf("Old Credit")), video("title", "Old Credit - Song"))
        assertTrue(ArtistVideoCatalogViewModel.forArtist(videos, "Current", first.catalogArtistNames, listOf(first, other)).isEmpty())
        assertEquals(listOf("current"), ArtistVideoCatalogViewModel.forArtist(
            listOf(video("current", "Film", listOf("Current"))), "Current", first.catalogArtistNames, listOf(first, other)).map { it.id })
    }

    @Test fun titleInferenceUsesUnicodeWordBoundariesNotPartialArtistFragments() {
        val page = ArtistPageUi("zweizwei-custom", ArtistPageBrand.Zweizwei, "Étoile")
        val videos = listOf(video("exact", "Étoile - Song"), video("prefix", "αÉtoile - Song"), video("suffix", "Étoile九 - Song"))
        assertEquals(listOf("exact"), ArtistVideoCatalogViewModel.forArtist(videos, page.artistName,
            page.catalogArtistNames, listOf(page)).map { it.id })
    }

    @Test fun acceptedStableIdKeepsItsOwnUniqueCreditsAfterTheDisplayNameBecomesAmbiguous() {
        val first = ArtistPageUi("first", ArtistPageBrand.Zweizwei, "Twin", catalogArtistNames = listOf("Original One", "Twin"))
        val other = first.copy(slug = "second", catalogArtistNames = listOf("Original Two", "Twin"))
        val videos = listOf(video("own", "Film", listOf("Original One")), video("other", "Film", listOf("Original Two")),
            video("ambiguous", "Film", listOf("Twin")))
        assertEquals(listOf("own"), ArtistVideoCatalogViewModel.forArtist(videos, "Twin", first.catalogArtistNames,
            listOf(first, other), "first").map { it.id })
    }

    private fun video(id: String, title: String, artists: List<String> = emptyList()) = VideoHubItem(
        id, title, "", "", "", "", "", "", "", "", "", true, false,
        createdAtMillis = if (id == "new") 2 else 1, catalogArtists = artists,
    )
}
