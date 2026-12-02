package com.nash.skyos.ui.model

import com.skydown.shared.model.Track
import org.junit.Assert.assertEquals
import org.junit.Test

/** Actual session with a memory transport; no players, streams, provider SDKs or accounts. */
class MusicPreviewHandoffTest {
    private val track = Track(7, 8, spotifyTrackId = "work", trackName = "Work", previewUrl = "https://example.test/work.mp3")

    @Test fun failedPreviewSurvivesVideoAndLifecyclePausesAndRetriesAsAFreshStartAtItsCheckpoint() {
        val transport = HandoffTransport()
        val session = MusicPreviewSession(transport)
        session.toggle(track, "Artist")
        transport.position = 7_200
        transport.callbacks.last()(MusicPreviewEvent.Failed)
        val old = transport.callbacks.last()
        transport.position = 0
        session.pause()
        session.setForeground(false); session.setMediaRootVisible(false)
        session.setForeground(true); session.setMediaRootVisible(true)
        session.pause()
        assertEquals(MusicPreviewPhase.Failed, session.state.value.phase)
        assertEquals(7_200L, session.state.value.positionMillis)
        assertEquals(0, transport.resumes)
        session.toggle(track, "Artist")
        assertEquals(2, transport.starts)
        assertEquals(0, transport.resumes)
        assertEquals(7_200L, transport.position)
        old(MusicPreviewEvent.Playing)
        assertEquals(MusicPreviewPhase.Loading, session.state.value.phase)
    }

    @Test fun repeatedPauseDoesNotReplaceTheFirstConfirmedCheckpointOrResumeOnReturn() {
        val transport = HandoffTransport()
        val session = MusicPreviewSession(transport)
        session.toggle(track, "Artist")
        transport.position = 6_800
        session.pause()
        transport.position = 0
        session.pause(); session.setForeground(false); session.setForeground(true)
        assertEquals(6_800L, session.state.value.positionMillis)
        assertEquals(MusicPreviewPhase.Paused, session.state.value.phase)
        assertEquals(0, transport.resumes)
        assertEquals("Artist", session.state.value.artistScope)
    }

    @Test fun lostPausedTransportRebuildsOnlyOnExplicitPlayAtTheSavedCheckpoint() {
        val transport = HandoffTransport()
        val session = MusicPreviewSession(transport)
        session.toggle(track); transport.position = 8_420; session.pause()
        transport.retained = null; transport.position = 0
        session.pause(); session.setForeground(false); session.setForeground(true)
        assertEquals(8_420L, session.state.value.positionMillis)
        assertEquals(1, transport.starts)
        session.toggle(track)
        assertEquals(2, transport.starts)
        assertEquals(0, transport.resumes)
        assertEquals(8_420L, transport.position)
    }

    @Test fun rootVisibilityDoesNotInterruptAnActiveArtistPermitButClosingTheLastPermitDoes() {
        val transport = HandoffTransport()
        val session = MusicPreviewSession(transport)
        session.beginArtistPresentation("artist")
        session.toggle(track); transport.callbacks.last()(MusicPreviewEvent.Playing)
        transport.position = 4_100
        session.setMediaRootVisible(false)
        assertEquals(MusicPreviewPhase.Playing, session.state.value.phase)
        session.endArtistPresentation("artist")
        assertEquals(MusicPreviewPhase.Paused, session.state.value.phase)
        assertEquals(4_100L, session.state.value.positionMillis)
        session.setMediaRootVisible(true)
        assertEquals(0, transport.resumes)
    }
}

internal class HandoffTransport : MusicPreviewTransport {
    var starts = 0
    var resumes = 0
    var position = 0L
    var retained: MusicPreviewIdentity? = null
    var lastStartMillis = 0L
    val callbacks = mutableListOf<(MusicPreviewEvent) -> Unit>()
    override fun start(identity: MusicPreviewIdentity, positionMillis: Long, observer: (MusicPreviewEvent) -> Unit) {
        starts++; position = positionMillis; lastStartMillis = positionMillis; callbacks += observer; retained = identity
    }
    override fun resume(observer: (MusicPreviewEvent) -> Unit) { resumes++; callbacks += observer }
    override fun pause() = Unit
    override fun positionMillis(): Long = position
    override fun retains(identity: MusicPreviewIdentity): Boolean = retained == identity
    override fun clear() { position = 0; retained = null }
    override fun close() = Unit
}
