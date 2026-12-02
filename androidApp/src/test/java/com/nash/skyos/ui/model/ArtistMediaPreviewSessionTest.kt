package com.nash.skyos.ui.model

import com.skydown.shared.model.Track
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Test

/** Actual preview state owner, using a memory transport. Grants are never play or network commands. */
class ArtistMediaPreviewSessionTest {
    private val track = Track(1, 2, trackName = "Work", previewUrl = "https://example.test/preview.mp3")

    @Test fun inactiveVideoRootRequiresAnExplicitPermitAndThenAnExplicitPlayAction() {
        val player = MemoryArtistPreviewTransport()
        val session = MusicPreviewSession(player)
        session.setMediaRootVisible(false)
        session.toggle(track)
        assertEquals(0, player.starts)
        session.beginArtistPresentation("tap1")
        assertEquals(0, player.starts)
        assertEquals(MusicPreviewPhase.Empty, session.state.value.phase)
        session.toggle(track)
        assertEquals(1, player.starts)
        session.endArtistPresentation("tap1")
        assertEquals(MusicPreviewPhase.Paused, session.state.value.phase)
        session.toggle(track)
        assertEquals(0, player.resumes)
    }

    @Test fun staleReleaseAndLateEventsCannotInterruptOrReactivateTheNewPresentation() {
        val player = MemoryArtistPreviewTransport()
        val session = MusicPreviewSession(player)
        session.setMediaRootVisible(false)
        session.beginArtistPresentation("tap1"); session.toggle(track)
        val old = player.callbacks.last()
        session.endArtistPresentation("tap1")
        session.beginArtistPresentation("tap2"); session.toggle(track)
        player.callbacks.last()(MusicPreviewEvent.Playing)
        session.endArtistPresentation("tap1")
        old(MusicPreviewEvent.Ended)
        assertEquals(MusicPreviewPhase.Playing, session.state.value.phase)
        session.endArtistPresentation("tap2")
        player.callbacks.last()(MusicPreviewEvent.Playing)
        assertEquals(MusicPreviewPhase.Paused, session.state.value.phase)
        assertFalse(player.playing)
    }

    @Test fun foregroundAndRootReturnNeverAutomaticallyResumeAnArtistPreview() {
        val player = MemoryArtistPreviewTransport()
        val session = MusicPreviewSession(player)
        session.setMediaRootVisible(false)
        session.beginArtistPresentation("tap"); session.toggle(track)
        val old = player.callbacks.last()
        player.position = 3_400
        session.setForeground(false)
        old(MusicPreviewEvent.Playing)
        session.setMediaRootVisible(true); session.setMediaRootVisible(false)
        session.setForeground(true)
        assertEquals(1, player.starts)
        assertEquals(0, player.resumes)
        assertFalse(player.playing)
        assertEquals(3_400L, player.position)
        session.toggle(track)
        assertEquals(1, player.resumes)
    }

    @Test fun accountEpochRetiresThePermitEvenWhenTheSameAccountNameReturns() {
        var account = 1L
        val player = MemoryArtistPreviewTransport()
        val session = MusicPreviewSession(player) { account }
        session.bindAccount(account); session.setMediaRootVisible(false)
        session.beginArtistPresentation("old"); session.toggle(track)
        val old = player.callbacks.last()
        account = 3L
        session.bindAccount(account)
        session.toggle(track)
        old(MusicPreviewEvent.Playing)
        assertEquals(MusicPreviewPhase.Empty, session.state.value.phase)
        assertEquals(1, player.starts)
        session.beginArtistPresentation("fresh"); session.toggle(track)
        assertEquals(2, player.starts)
        session.endArtistPresentation("old")
        assertEquals(MusicPreviewPhase.Loading, session.state.value.phase)
    }
}

internal class MemoryArtistPreviewTransport : MusicPreviewTransport {
    var starts = 0
    var resumes = 0
    var position = 0L
    var playing = false
    var retained: MusicPreviewIdentity? = null
    val callbacks = mutableListOf<(MusicPreviewEvent) -> Unit>()
    override fun start(identity: MusicPreviewIdentity, positionMillis: Long, observer: (MusicPreviewEvent) -> Unit) {
        starts++; position = positionMillis; playing = true; callbacks += observer; retained = identity
    }
    override fun resume(observer: (MusicPreviewEvent) -> Unit) { resumes++; playing = true; callbacks += observer }
    override fun pause() { playing = false }
    override fun positionMillis(): Long = position
    override fun retains(identity: MusicPreviewIdentity): Boolean = retained == identity
    override fun clear() { playing = false; position = 0; retained = null }
    override fun close() = Unit
}
