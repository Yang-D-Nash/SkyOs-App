package com.nash.skyos.ui.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/** Actual pure selection/checkpoint contracts, never a WebView, stream or account. */
class ArtistVideoSelectionTest {
    private val url = "https://youtu.be/AAAAAAAAAAA"
    private val selected = ArtistVideoSelection().select("clip", url)

    @Test fun incompleteChoiceDoesNotOverwriteAndExactSourceMustMatch() {
        assertFalse(ArtistVideoSelection().matches("", ""))
        assertEquals(selected, selected.select("", url).select("other", ""))
        assertTrue(selected.matches("clip", url))
        assertFalse(selected.matches("other", url))
        assertFalse(selected.matches("clip", "$url&changed"))
    }
    @Test fun unsettledCatalogDoesNotRevokeSelectionAndSettledExactSourceRetainsIt() {
        assertEquals(selected, selected.reconcile(emptyList(), settled = false))
        assertEquals(selected, selected.reconcile(listOf("clip" to url, "other" to "other-url"), settled = true))
    }
    @Test fun removedReplacedOrAmbiguousSourcesAreNotSilentlyReselected() {
        assertEquals(ArtistVideoSelection(), selected.reconcile(emptyList(), settled = true))
        assertEquals(ArtistVideoSelection(), selected.reconcile(listOf("clip" to "changed"), settled = true))
        assertEquals(ArtistVideoSelection(), selected.reconcile(listOf("clip" to url, "clip" to url), settled = true))
    }
    @Test fun reopeningKeepsSelectionAndActualPositionButRejectsOldCapture() {
        val session = YouTubePlaybackSession { 1L }
        val first = checkNotNull(session.begin("AAAAAAAAAAA", "first"))
        assertTrue(session.receive(YouTubePlaybackCheckpoint.Sample(1, YouTubePlaybackCheckpoint.State.Playing, 42.5, 120.0), first))
        session.close(first)
        val reopened = checkNotNull(session.begin("AAAAAAAAAAA", "reopen"))
        assertEquals(42.5, reopened.startSeconds, 0.0)
        assertTrue(selected.matches("clip", url))
        assertFalse(session.receive(YouTubePlaybackCheckpoint.Sample(2, YouTubePlaybackCheckpoint.State.Paused, 99.0), first))
        assertTrue(session.receive(YouTubePlaybackCheckpoint.Sample(1, YouTubePlaybackCheckpoint.State.Ready, 0.0), reopened))
        assertEquals(42.5, checkNotNull(session.savedPosition("AAAAAAAAAAA")), 0.0)
    }
    @Test fun newAccountLifetimeDoesNotInheritPlaybackAndFreshCatalogFocusIsEmpty() {
        var epoch = 1L
        val session = YouTubePlaybackSession { epoch }
        val first = checkNotNull(session.begin("AAAAAAAAAAA", "first"))
        assertTrue(session.receive(YouTubePlaybackCheckpoint.Sample(1, YouTubePlaybackCheckpoint.State.Playing, 42.5), first))
        epoch = 2
        assertFalse(session.receive(YouTubePlaybackCheckpoint.Sample(2, YouTubePlaybackCheckpoint.State.Playing, 99.0), first))
        assertNull(session.savedPosition("AAAAAAAAAAA"))
        assertFalse(ArtistVideoSelection().matches(selected.id, selected.url))
    }
}
