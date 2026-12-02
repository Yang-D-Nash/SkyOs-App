package com.nash.skyos.ui.model

import com.nash.skyos.data.ArtistPageBrand
import com.nash.skyos.data.ArtistPageUi
import com.nash.skyos.ui.component.VideoArtistPresentation
import com.skydown.shared.model.Track
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/** Production presentation owner with in-memory account epochs, public pages and preview transport. */
class VideoArtistPresentationTest {
    private val page = ArtistPageUi("actual-id", ArtistPageBrand.Zweizwei, "Current", catalogArtistNames = listOf("Old", "Current"))
    private val track = Track(1, 2, trackName = "Work", previewUrl = "https://example.test/preview.mp3")

    @Test fun validOpenGrantsButDoesNotPlayAndClosePreservesTheSourceOwnedOutsideThisOwner() {
        val transport = MemoryArtistPreviewTransport()
        val preview = MusicPreviewSession(transport).apply { setMediaRootVisible(false) }
        val owner = VideoArtistPresentation(preview) { 1 }
        assertTrue(owner.open("tap", "source", "Old", page.slug, listOf(page), 1))
        assertEquals("source", owner.active?.sourceVideoID)
        assertEquals(0, transport.starts)
        preview.toggle(track)
        assertEquals(1, transport.starts)
        assertTrue(owner.close("tap"))
        assertNull(owner.active)
        assertFalse(transport.playing)
        preview.toggle(track)
        assertEquals(0, transport.resumes)
    }

    @Test fun accountChangeMasksTheOldCoverBeforeRebindingAndRejectsOldCallbacksAcrossAba() {
        var account = 1L
        val transport = MemoryArtistPreviewTransport()
        val preview = MusicPreviewSession(transport) { account }
        preview.setMediaRootVisible(false)
        val owner = VideoArtistPresentation(preview) { account }
        assertTrue(owner.open("old", "source", "Old", page.slug, listOf(page), 1))
        account = 3L
        assertNull(owner.active)
        assertFalse(owner.open("stale", "source", "Old", page.slug, listOf(page), 1))
        owner.bindAccount()
        assertTrue(owner.open("fresh", "source", "Old", page.slug, listOf(page), 3))
        assertFalse(owner.close("old"))
        assertEquals("fresh", owner.active?.id)
    }

    @Test fun unavailableTargetPausesWithoutClosingOrRegrantingAndStaleDisposalCannotCloseTheNextCover() {
        val transport = MemoryArtistPreviewTransport()
        val preview = MusicPreviewSession(transport).apply { setMediaRootVisible(false) }
        val owner = VideoArtistPresentation(preview) { 1 }
        assertTrue(owner.open("one", "source", "Old", page.slug, listOf(page), 1))
        preview.toggle(track)
        owner.pauseUnavailable("one")
        assertEquals("one", owner.active?.id)
        assertFalse(transport.playing)
        assertTrue(owner.close("one"))
        assertTrue(owner.open("two", "source", "Old", page.slug, listOf(page), 1))
        assertFalse(owner.close("one"))
        owner.reset()
        assertNull(owner.active)
        preview.toggle(track)
        assertEquals(0, transport.resumes)
    }

    @Test fun invalidOpenNeverGrantsPreviewPermissionOrQueuesItForLaterRegistryChanges() {
        val transport = MemoryArtistPreviewTransport()
        val preview = MusicPreviewSession(transport).apply { setMediaRootVisible(false) }
        val owner = VideoArtistPresentation(preview) { 1 }
        assertFalse(owner.open("invalid", "source", "Old", page.slug, emptyList(), 1))
        assertFalse(owner.open("invalid", "source", "Old", page.slug, listOf(page), 1))
        preview.toggle(track)
        assertEquals(0, transport.starts)
        assertNull(owner.active)
    }
}
