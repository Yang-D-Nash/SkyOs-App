package com.nash.skyos.ui.model

import com.skydown.shared.model.Track
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/** Fake transport only: no Android SDK player, network, Firestore, streams or real accounts. */
class MusicPreviewSessionTest {
    private val first = Track(17, 4, spotifyArtistId = "artist-a", spotifyTrackId = "track-a",
        artistName = "Artist A", trackName = "Work A", previewUrl = "https://example.test/a.mp3")
    private val second = first.copy(trackId = 18, spotifyArtistId = "artist-b", spotifyTrackId = "track-b",
        artistName = "Artist B", trackName = "Work B", previewUrl = "https://example.test/b.mp3")

    private class Fake : MusicPreviewTransport {
        val observers = mutableListOf<(MusicPreviewEvent) -> Unit>()
        var starts = 0
        var resumes = 0
        var pauses = 0
        var clears = 0
        var closes = 0
        var position = 0L
        var playWhenReady = false
        var failsStart = false
        var retained: MusicPreviewIdentity? = null
        override fun start(identity: MusicPreviewIdentity, positionMillis: Long, observer: (MusicPreviewEvent) -> Unit) {
            starts++; observers += observer; position = positionMillis; playWhenReady = true; retained = identity
            if (failsStart) throw IllegalStateException("fake failure")
        }
        override fun resume(observer: (MusicPreviewEvent) -> Unit) { resumes++; observers += observer; playWhenReady = true }
        override fun pause() { pauses++; playWhenReady = false }
        override fun positionMillis() = position
        override fun retains(identity: MusicPreviewIdentity) = retained == identity
        override fun clear() { clears++; position = 0; playWhenReady = false; retained = null }
        override fun close() { closes++ }
        fun emit(event: MusicPreviewEvent) = observers.last()(event)
    }

    @Test fun selectingHomeWorkIsMetadataOnlyAndSameWorkNavigationDoesNotReload() {
        val transport = Fake(); val session = MusicPreviewSession(transport)
        session.select(first, "Artist A")
        assertEquals(0, transport.starts)
        assertEquals(MusicPreviewPhase.Paused, session.state.value.phase)
        session.toggle(first, "Artist A"); transport.emit(MusicPreviewEvent.Playing)
        transport.position = 8_420
        session.select(first.copy(trackName = "Updated work title"), "Artist A")
        assertEquals(1, transport.starts)
        assertEquals(8_420L, transport.position)
        assertEquals(MusicPreviewPhase.Playing, session.state.value.phase)
        assertEquals("Updated work title", session.state.value.track?.trackName)
    }

    @Test fun videoAndExternalPausePreserveIdentityAndPositionUntilExplicitResume() {
        val transport = Fake(); val session = MusicPreviewSession(transport)
        session.toggle(first, "Artist A"); transport.emit(MusicPreviewEvent.Playing)
        transport.position = 7_125
        session.pause()
        assertFalse(transport.playWhenReady)
        assertEquals(MusicPreviewPhase.Paused, session.state.value.phase)
        assertEquals(MusicPreviewIdentity.of(first), session.state.value.identity)
        assertEquals(7_125L, session.state.value.positionMillis)
        session.toggle(first, "Artist A")
        assertEquals(1, transport.starts)
        assertEquals(1, transport.resumes)
        assertEquals(7_125L, transport.position)
        transport.emit(MusicPreviewEvent.Playing)
        assertEquals(MusicPreviewPhase.Playing, session.state.value.phase)
    }

    @Test fun loadingCanBeCancelledAndLatePlaybackDoesNotRestartIt() {
        val transport = Fake(); val session = MusicPreviewSession(transport)
        session.toggle(first, "Artist A")
        val old = transport.observers.last()
        assertEquals(MusicPreviewPhase.Loading, session.state.value.phase)
        session.toggle(first, "Artist A")
        old(MusicPreviewEvent.Playing)
        old(MusicPreviewEvent.Failed)
        old(MusicPreviewEvent.Ended)
        assertFalse(transport.playWhenReady)
        assertEquals(MusicPreviewPhase.Paused, session.state.value.phase)
        assertEquals(first, session.state.value.track)
    }

    @Test fun changingArtistOrSourceWithSameIntegerIdDoesNotReuseTheWrongPlayerItem() {
        val transport = Fake(); val session = MusicPreviewSession(transport)
        session.toggle(first, "Artist A")
        session.toggle(second.copy(trackId = first.trackId), "Artist B")
        assertEquals(2, transport.starts)
        session.toggle(second.copy(trackId = first.trackId, previewUrl = "https://example.test/new.mp3"), "Artist B")
        assertEquals(3, transport.starts)
        assertEquals("https://example.test/new.mp3", session.state.value.identity?.source)
    }

    @Test fun oldTrackCallbacksCannotChangeANewerTrackEvenWhenTheViewReturnsToA() {
        val transport = Fake(); val session = MusicPreviewSession(transport)
        session.toggle(first, "Artist A"); val originalA = transport.observers.last()
        session.toggle(second, "Artist B")
        session.toggle(first, "Artist A")
        originalA(MusicPreviewEvent.Playing)
        originalA(MusicPreviewEvent.Failed)
        originalA(MusicPreviewEvent.Ended)
        assertEquals(first, session.state.value.track)
        assertEquals(MusicPreviewPhase.Loading, session.state.value.phase)
    }

    @Test fun accountResetRejectsOldRepliesAcrossAtoBtoA() {
        val transport = Fake(); val session = MusicPreviewSession(transport)
        session.bindAccount(1); session.toggle(first, "Artist A")
        val originalA = transport.observers.last()
        session.bindAccount(2)
        assertEquals(MusicPreviewPhase.Empty, session.state.value.phase)
        session.toggle(second, "Artist B")
        val originalB = transport.observers.last()
        session.bindAccount(3); session.toggle(first, "Artist A")
        originalA(MusicPreviewEvent.Playing); originalB(MusicPreviewEvent.Ended)
        assertEquals(MusicPreviewPhase.Loading, session.state.value.phase)
        assertEquals(first, session.state.value.track)
        session.bindAccount(3)
        assertEquals(first, session.state.value.track)
    }

    @Test fun accountChangesInvalidateCallbacksEvenBeforeTheComposeEffectCanRebind() {
        var account = 1L
        val transport = Fake(); val session = MusicPreviewSession(transport) { account }
        session.toggle(first, "Artist A"); val old = transport.observers.last()
        account = 3L // A → B → A may occur entirely between UI frames
        old(MusicPreviewEvent.Playing)
        assertEquals(MusicPreviewPhase.Empty, session.state.value.phase)
        assertFalse(transport.playWhenReady)
        session.toggle(first, "Artist A")
        old(MusicPreviewEvent.Ended)
        assertEquals(MusicPreviewPhase.Loading, session.state.value.phase)
    }

    @Test fun backgroundAndReturnNeverAutoplayAndRejectActivationsWhileHidden() {
        val transport = Fake(); val session = MusicPreviewSession(transport)
        session.toggle(first, "Artist A"); transport.emit(MusicPreviewEvent.Playing)
        transport.position = 5_000
        val old = transport.observers.last()
        session.setForeground(false)
        session.toggle(second, "Artist B")
        old(MusicPreviewEvent.Playing)
        session.setForeground(true)
        assertEquals(1, transport.starts)
        assertEquals(0, transport.resumes)
        assertFalse(transport.playWhenReady)
        assertEquals(5_000L, session.state.value.positionMillis)
        assertEquals(MusicPreviewPhase.Paused, session.state.value.phase)
    }

    @Test fun leavingMediaRootsPausesAndBlocksCallbacksAndTogglesUntilExplicitResume() {
        val transport = Fake(); val session = MusicPreviewSession(transport)
        session.toggle(first, "Artist A"); transport.emit(MusicPreviewEvent.Playing)
        transport.position = 6_900
        val old = transport.observers.last()
        session.setMediaRootVisible(false)
        old(MusicPreviewEvent.Playing); old(MusicPreviewEvent.Failed); old(MusicPreviewEvent.Ended)
        session.toggle(second, "Artist B")
        assertEquals(1, transport.starts)
        assertEquals(first, session.state.value.track)
        assertEquals(6_900L, session.state.value.positionMillis)
        assertEquals(MusicPreviewPhase.Paused, session.state.value.phase)
        assertFalse(transport.playWhenReady)
        session.setMediaRootVisible(true)
        assertFalse(transport.playWhenReady)
        assertEquals(0, transport.resumes)
        session.toggle(first, "Artist A")
        assertEquals(1, transport.resumes)
        assertEquals(6_900L, transport.position)
    }

    @Test fun activityStartCannotOverrideInactiveRootAndRootReturnCannotOverrideBackground() {
        val transport = Fake(); val session = MusicPreviewSession(transport)
        session.toggle(first, "Artist A")
        session.setMediaRootVisible(false)
        session.setForeground(false); session.setForeground(true)
        session.toggle(first, "Artist A")
        assertEquals(0, transport.resumes)
        session.setForeground(false)
        session.setMediaRootVisible(true)
        session.toggle(first, "Artist A")
        assertEquals(0, transport.resumes)
        session.setForeground(true)
        assertFalse(transport.playWhenReady)
        session.toggle(first, "Artist A")
        assertEquals(1, transport.resumes)
    }

    @Test fun publicMediaRootsAreMatchedExactlyAndHiddenShellAlwaysDeniesPlayback() {
        assertTrue(MusicPreviewRootPolicy.isMediaRoot("home", shellVisible = true))
        assertTrue(MusicPreviewRootPolicy.isMediaRoot("music", shellVisible = true))
        listOf(null, "shop", "chats", "ai", "video", "music/settings", "artist", "HOME", "myhome").forEach {
            assertFalse(MusicPreviewRootPolicy.isMediaRoot(it, shellVisible = true))
        }
        assertFalse(MusicPreviewRootPolicy.isMediaRoot("home", shellVisible = false))
        assertFalse(MusicPreviewRootPolicy.isMediaRoot("music", shellVisible = false))
    }

    @Test fun focusInterruptionDisarmsAutoResumeAndKeepsTheWork() {
        val transport = Fake(); val session = MusicPreviewSession(transport)
        session.toggle(first, "Artist A"); transport.emit(MusicPreviewEvent.Playing)
        val interrupted = transport.observers.last()
        interrupted(MusicPreviewEvent.Paused)
        interrupted(MusicPreviewEvent.Playing)
        assertEquals(MusicPreviewPhase.Paused, session.state.value.phase)
        assertEquals(first, session.state.value.track)
        assertFalse(transport.playWhenReady)
    }

    @Test fun failureRetainsWorkAndRetryUsesFreshAttemptAtTheSavedPosition() {
        val transport = Fake(); val session = MusicPreviewSession(transport)
        session.toggle(first, "Artist A"); transport.position = 2_500
        val failed = transport.observers.last()
        failed(MusicPreviewEvent.Failed)
        assertEquals(MusicPreviewPhase.Failed, session.state.value.phase)
        session.toggle(first, "Artist A")
        assertEquals(2, transport.starts)
        assertEquals(2_500L, transport.position)
        failed(MusicPreviewEvent.Ended)
        assertEquals(MusicPreviewPhase.Loading, session.state.value.phase)
        transport.emit(MusicPreviewEvent.Playing)
        assertEquals(MusicPreviewPhase.Playing, session.state.value.phase)
    }

    @Test fun synchronousAdapterFailureBecomesRetryableNotPermanentLoading() {
        val transport = Fake().apply { failsStart = true }; val session = MusicPreviewSession(transport)
        session.toggle(first, "Artist A")
        assertEquals(MusicPreviewPhase.Failed, session.state.value.phase)
        assertFalse(transport.playWhenReady)
        transport.failsStart = false; session.toggle(first, "Artist A")
        assertEquals(2, transport.starts)
    }

    @Test fun endAndExplicitClearRemoveContextAndLateCallbacksAreIgnored() {
        val transport = Fake(); val session = MusicPreviewSession(transport)
        session.toggle(first, "Artist A"); val ended = transport.observers.last()
        ended(MusicPreviewEvent.Ended)
        ended(MusicPreviewEvent.Playing)
        assertNull(session.state.value.identity)
        assertEquals(MusicPreviewPhase.Empty, session.state.value.phase)
        session.toggle(second, "Artist B"); val cleared = transport.observers.last()
        session.clear(); cleared(MusicPreviewEvent.Playing)
        assertEquals(MusicPreviewPhase.Empty, session.state.value.phase)
    }

    @Test fun closeIsIdempotentAndNoCallbacksOrActionsCanReviveTheOwner() {
        val transport = Fake(); val session = MusicPreviewSession(transport)
        session.toggle(first, "Artist A"); val late = transport.observers.last()
        session.close(); session.close(); session.toggle(second, "Artist B"); late(MusicPreviewEvent.Playing)
        assertEquals(1, transport.closes)
        assertEquals(1, transport.starts)
        assertEquals(MusicPreviewPhase.Empty, session.state.value.phase)
    }

    @Test fun unsupportedOrCredentialBearingSourcesNeverStartNetworkPlayback() {
        val transport = Fake(); val session = MusicPreviewSession(transport)
        listOf(null, "", "http://example.test/a.mp3", "https:///a.mp3", "https://user:pass@example.test/a.mp3").forEach {
            session.toggle(first.copy(previewUrl = it), "Artist A")
        }
        assertEquals(0, transport.starts)
        assertEquals(MusicPreviewPhase.Empty, session.state.value.phase)
    }

    @Test fun browseDoesNotRewriteActualArtistCreditOrInventAnArtistMatch() {
        val transport = Fake(); val session = MusicPreviewSession(transport)
        session.toggle(first, "Artist A")
        assertFalse(session.state.value.belongsTo("Artist B", listOf(second)))
        assertEquals("Artist A", session.state.value.track?.artistName)
        assertTrue(session.state.value.belongsTo("Artist A"))
        val unscoped = MusicPreviewSession(Fake()).apply { select(first) }
        assertFalse(unscoped.state.value.belongsTo("Artist A")) // no name-only fallback
        assertTrue(unscoped.state.value.belongsTo("Artist A", listOf(first)))
    }
}
