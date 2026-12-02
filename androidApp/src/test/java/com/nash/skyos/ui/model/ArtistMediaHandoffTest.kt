package com.nash.skyos.ui.model

import com.nash.skyos.data.ArtistPageBrand
import com.nash.skyos.data.ArtistPageUi
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class ArtistMediaHandoffTest {
    private val page = ArtistPageUi("legacy-id", ArtistPageBrand.Zweizwei, "New Name", catalogArtistNames = listOf("Original", "New Name"))

    @Test fun linksDeduplicateStablePagesButUnknownAndAmbiguousCreditsRemainPlain() {
        val links = ArtistMediaHandoffState.links(listOf("Original", "New Name", "Unknown"), listOf(page))
        assertEquals(listOf(ArtistMediaLink("Original", "New Name", "legacy-id"), ArtistMediaLink("Unknown", "Unknown", null)), links)
        val other = page.copy(slug = "other", artistName = "Other", catalogArtistNames = listOf("Original", "Other"))
        assertNull(ArtistMediaHandoffState.links(listOf("Original"), listOf(page, other)).single().pageID)
        assertNull(ArtistMediaHandoffState.links(listOf("Original"), listOf(page.copy(isPlaceholder = true))).single().pageID)
    }

    @Test fun sharedCurrentLabelIsDisambiguatedByTheActualUniqueCredit() {
        val first = page.copy(artistName = "Twin", catalogArtistNames = listOf("Original A", "Twin"))
        val other = first.copy(slug = "other", catalogArtistNames = listOf("Original B", "Twin"))
        assertEquals(listOf("Twin · Original A", "Twin · Original B"),
            ArtistMediaHandoffState.links(listOf("Original A", "Original B"), listOf(first, other)).map { it.title })
    }

    @Test fun openCloseAndImmediateReplayNeverReplaceANewerPresentation() {
        val state = ArtistMediaHandoffState()
        assertTrue(state.open("tap1", "video", "Original", page.slug, listOf(page)))
        assertFalse(state.open("tap2", "video", "Original", page.slug, listOf(page)))
        assertFalse(state.close("tap2"))
        assertTrue(state.close("tap1"))
        assertFalse(state.open("tap1", "video", "Original", page.slug, listOf(page)))
        assertTrue(state.open("tap2", "video", "Original", page.slug, listOf(page)))
        assertFalse(state.close("tap1"))
        assertEquals("tap2", state.active?.id)
    }

    @Test fun failedEventsAndResetAreBoundedAndNeverAutomaticallyOpenOnRegistryUpdates() {
        val state = ArtistMediaHandoffState()
        assertFalse(state.open("failed", "video", "Original", page.slug, emptyList()))
        assertFalse(state.open("failed", "video", "Original", page.slug, listOf(page)))
        assertTrue(state.open("fresh", "video", "Original", page.slug, listOf(page)))
        state.reset()
        assertNull(state.target(listOf(page)))
        assertFalse(state.open("fresh", "video", "Original", page.slug, listOf(page)))
    }

    @Test fun acceptedTargetUsesIdThroughRenameLaterAmbiguityRemovalAndReaddition() {
        val state = ArtistMediaHandoffState()
        assertTrue(state.open("tap", "video", "Original", page.slug, listOf(page)))
        val renamed = page.copy(artistName = "Twin", catalogArtistNames = listOf("Original", "Twin"))
        val other = renamed.copy(slug = "other")
        assertEquals(renamed, state.target(listOf(renamed, other)))
        assertNull(state.target(emptyList()))
        assertNull(state.target(listOf(renamed.copy(isPlaceholder = true))))
        assertEquals(renamed, state.target(listOf(renamed)))
        assertEquals("tap", state.active?.id)
    }

    @Test fun wrongDocumentAndAmbiguousCreditNeverAuthorizeAValidLookingName() {
        val state = ArtistMediaHandoffState()
        assertFalse(state.open("wrong", "video", "Original", "zweizwei-new-name", listOf(page)))
        assertFalse(state.open("empty", "", "Original", page.slug, listOf(page)))
        assertFalse(state.open("ambiguous", "video", "Original", page.slug, listOf(page, page.copy(slug = "other"))))
        assertFalse(state.open("placeholder", "video", "Original", page.slug, listOf(page.copy(isPlaceholder = true))))
    }

    @Test fun onlyTheCurrentlySelectedAndLoadedFactualSourceCanOpenAnArtist() {
        assertTrue(ArtistMediaSourceSelection.allows("video", "video", false, "video", listOf("Original"), "Original"))
        assertFalse(ArtistMediaSourceSelection.allows("video", "newer-video", false, "video", listOf("Original"), "Original"))
        assertFalse(ArtistMediaSourceSelection.allows("video", "video", true, "video", listOf("Original"), "Original"))
        assertFalse(ArtistMediaSourceSelection.allows("video", "video", false, null, listOf("Original"), "Original"))
        assertFalse(ArtistMediaSourceSelection.allows("video", "video", false, "video", listOf("Adnan"), "Original"))
        assertFalse(ArtistMediaSourceSelection.allows("video", "video", false, "video", listOf("Original"), "Original", editorBusy = true))
    }
}
