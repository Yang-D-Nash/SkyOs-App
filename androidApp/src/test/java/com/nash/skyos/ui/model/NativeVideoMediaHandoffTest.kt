package com.nash.skyos.ui.model

import androidx.media3.common.Player
import com.nash.skyos.data.MediaPlaybackArbitrator
import com.nash.skyos.ui.component.NativeVideoMediaOwnershipObserver
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/** Actual scoped observer/session/checkpoint/arbiter, memory ports only; no native player or stream. */
class NativeVideoMediaHandoffTest {
    private val url = "https://example.invalid/work.mp4"

    @Test fun inlineReelOriginalAndReturnKeepPositionWhenTheSourceCapturesBeforeTheNextLease() {
        val checkpoint = NativeVideoPlaybackCheckpoint()
        val arbitration = MediaPlaybackArbitrator()
        val effects = mutableListOf<String>()
        val inline = NativeOwner("inline", checkpoint, arbitration, effects)
        assertEquals(0L, inline.prepare("work", url))
        inline.play(); inline.position = 5_100
        // The actual source route must synchronously capture before showing the next owner.
        assertTrue(inline.captureForHandoff())
        val reel = NativeOwner("reel", checkpoint, arbitration, effects)
        assertEquals(5_100L, reel.prepare("work", url))
        effects.clear(); reel.play()
        assertEquals(listOf("capture:inline:5100", "pause:inline"), effects)
        assertFalse(inline.playWhenReady)
        reel.position = 7_400
        assertTrue(reel.captureForHandoff())
        val original = NativeOwner("original", checkpoint, arbitration, effects)
        assertEquals(7_400L, original.prepare("work", url))
        effects.clear(); original.play()
        assertEquals(listOf("capture:reel:7400", "pause:reel"), effects)
        original.position = 8_900
        assertTrue(original.captureForHandoff())
        inline.position = 99_000; inline.close()
        reel.position = 98_000; reel.close()
        original.close()
        val returned = NativeOwner("returned", checkpoint, arbitration, effects)
        assertEquals(8_900L, returned.prepare("work", url))
        assertFalse(returned.playWhenReady)
        returned.observer.synchronize()
        assertFalse(returned.isPlaying)
        returned.close()
    }

    @Test fun musicTakesOverBufferingVideoAndOnlyANewExplicitVideoPlayCanTakeItBack() {
        val checkpoint = NativeVideoPlaybackCheckpoint()
        val arbitration = MediaPlaybackArbitrator()
        val effects = mutableListOf<String>()
        val video = NativeOwner("video", checkpoint, arbitration, effects)
        video.prepare("work", url)
        video.position = 6_700
        video.play(buffering = true)
        var musicPauses = 0
        val music = arbitration.register { musicPauses++ }
        effects.clear(); music.activate()
        assertEquals(listOf("capture:video:6700", "pause:video"), effects)
        assertFalse(video.playWhenReady)
        video.observer.onIsPlayingChanged(true)
        video.observer.onPlayWhenReadyChanged(true, Player.PLAY_WHEN_READY_CHANGE_REASON_USER_REQUEST)
        video.observer.synchronize()
        assertEquals(0, musicPauses)
        assertFalse(video.playWhenReady)
        assertEquals(6_700L, checkNotNull(video.session.activate("work", url)))
        video.play()
        assertEquals(1, musicPauses)
        music.close(); video.close()
    }

    @Test fun nativeAndYouTubeUseTheirOwnPositionsWhileDisplacingEachOtherWithoutAutoplay() {
        val checkpoint = NativeVideoPlaybackCheckpoint()
        val arbitration = MediaPlaybackArbitrator()
        val effects = mutableListOf<String>()
        val video = NativeOwner("native", checkpoint, arbitration, effects)
        video.prepare("work", url); video.play(); video.position = 4_500
        val youtube = YouTubeOwner(arbitration)
        youtube.play(1, 19.0)
        assertEquals(listOf("capture:native:4500", "pause:native"), effects)
        assertFalse(video.playWhenReady)
        assertEquals(19.0, checkNotNull(youtube.session.savedPosition("AAAAAAAAAAA")), 0.0)
        assertEquals(4_500L, checkNotNull(video.session.activate("work", url)))
        video.play()
        assertEquals(1, youtube.pauses)
        assertFalse(youtube.activity.isActive)
        youtube.play(2, 99.0) // Queued Playing before its correlated pause must not reclaim the native owner.
        assertTrue(video.playWhenReady)
        assertEquals(19.0, checkNotNull(youtube.session.savedPosition("AAAAAAAAAAA")), 0.0)
        youtube.pauseReply(3, 19.5)
        assertTrue(video.playWhenReady)
        youtube.play(4, 20.0)
        assertFalse(video.playWhenReady)
        assertEquals(20.0, checkNotNull(youtube.session.savedPosition("AAAAAAAAAAA")), 0.0)
        youtube.close(); video.close()
    }

    @Test fun retiredAccountAndSourceCannotCaptureOrReclaimAfterAReplacementStarts() {
        var epoch = 1L
        val checkpoint = NativeVideoPlaybackCheckpoint()
        val arbitration = MediaPlaybackArbitrator()
        val effects = mutableListOf<String>()
        val old = NativeOwner("old", checkpoint, arbitration, effects) { epoch }
        old.prepare("work", url); old.play(); old.position = 8_000
        assertTrue(old.captureForHandoff())
        epoch = 3L // A -> B -> A is a new lifetime, not reuse of A's old owner.
        val fresh = NativeOwner("fresh", checkpoint, arbitration, effects) { epoch }
        assertEquals(0L, fresh.prepare("work", url)); fresh.play(); fresh.position = 2_600
        assertTrue(fresh.captureForHandoff())
        effects.clear()
        old.playWhenReady = true; old.isPlaying = true
        old.observer.onIsPlayingChanged(true)
        assertTrue(fresh.playWhenReady)
        assertFalse(old.captureForHandoff())
        old.close()
        assertEquals(2_600L, fresh.session.activate("work", url))
        // An old native item's source URL must not impersonate the prepared exact source.
        fresh.actualSource = "https://example.invalid/replaced.mp4"
        assertFalse(fresh.captureForHandoff())
        fresh.observer.synchronize()
        val replacement = NativeOwner("replacement", checkpoint, arbitration, effects) { epoch }
        assertEquals(2_600L, replacement.prepare("work", url))
        replacement.play(); effects.clear()
        fresh.observer.onIsPlayingChanged(true)
        assertTrue(replacement.playWhenReady)
        assertTrue(effects.none { it == "pause:replacement" })
        fresh.close(); replacement.close()
    }

    @Test fun hiddenReturnAndCloseCannotRestartOrStealFromTheCurrentPlayer() {
        val arbitration = MediaPlaybackArbitrator()
        val effects = mutableListOf<String>()
        val native = NativeOwner("native", NativeVideoPlaybackCheckpoint(), arbitration, effects)
        native.prepare("work", url); native.play(); native.position = 3_300
        native.visible = false; native.observer.synchronize()
        assertEquals(listOf("capture:native:3300", "pause:native"), effects)
        val other = arbitration.register { effects += "pause:other" }; other.activate()
        native.visible = true; native.observer.synchronize()
        assertFalse(native.playWhenReady)
        native.observer.onIsPlayingChanged(true)
        assertTrue(effects.none { it == "pause:other" })
        native.close()
        native.playWhenReady = true; native.isPlaying = true
        native.observer.onIsPlayingChanged(true); native.observer.synchronize()
        assertTrue(effects.none { it == "pause:other" })
        other.close()
    }

    private class NativeOwner(private val name: String, checkpoint: NativeVideoPlaybackCheckpoint,
        arbitration: MediaPlaybackArbitrator, private val effects: MutableList<String>,
        private val currentEpoch: () -> Long = { 1L }) : NativeVideoPositionSource {
        private val epoch = currentEpoch()
        private var expectedWork: String? = null
        private var expectedSource: String? = null
        private var actualWork: String? = null
        var actualSource: String? = null
        var position = 0L
        var playWhenReady = false
        var isPlaying = false
        var visible = true
        private var state = Player.STATE_IDLE
        private var closed = false
        val session = NativeVideoPlaybackSession(checkpoint, this, currentEpoch)
        val observer = NativeVideoMediaOwnershipObserver({ playWhenReady }, { isPlaying }, { state }, { false },
            { !closed && epoch == currentEpoch() && expectedWork != null && actualWork == expectedWork && actualSource == expectedSource },
            { visible }, { effects += "capture:$name:$position"; session.capture() },
            { effects += "pause:$name"; playWhenReady = false; isPlaying = false }, arbitration)
        init { observer.attach() }
        fun prepare(work: String, source: String): Long {
            val restored = checkNotNull(session.activate(work, source))
            expectedWork = work; expectedSource = source; actualWork = work; actualSource = source
            position = restored; state = Player.STATE_READY
            observer.synchronize()
            return restored
        }
        fun play(buffering: Boolean = false) {
            playWhenReady = true; isPlaying = !buffering
            state = if (buffering) Player.STATE_BUFFERING else Player.STATE_READY
            observer.onPlayWhenReadyChanged(true, Player.PLAY_WHEN_READY_CHANGE_REASON_USER_REQUEST)
        }
        fun captureForHandoff(): Boolean = session.capture()
        fun close() { observer.close(); session.close(); closed = true }
        override fun workID() = actualWork
        override fun source() = actualSource
        override fun positionMillis() = position
        override fun completed() = state == Player.STATE_ENDED
    }

    private class YouTubeOwner(arbitration: MediaPlaybackArbitrator) {
        val session = YouTubePlaybackSession { 1L }
        private val lease = checkNotNull(session.begin("AAAAAAAAAAA", "youtube-memory-token"))
        private val observation = YouTubePlaybackObservation(session, lease)
        val activity = YouTubePlaybackActivity()
        var pauses = 0
        private val registration = arbitration.register { pauses++; activity.beginPause("youtube-pause-$pauses") }
        fun play(sequence: Long, seconds: Double) = receive(sequence, YouTubePlaybackCheckpoint.State.Playing, seconds)
        fun pauseReply(sequence: Long, seconds: Double) = receive(sequence, YouTubePlaybackCheckpoint.State.Paused,
            seconds, activity.pendingRequestID)
        private fun receive(sequence: Long, state: YouTubePlaybackCheckpoint.State, seconds: Double, requestID: String? = null) {
            val message = YouTubePlaybackMessage(lease.token, lease.videoID,
                YouTubePlaybackCheckpoint.Sample(sequence, state, seconds), requestID)
            activity.acknowledge(requestID, state)
            if (!activity.accepts(state) || observation.receive(message, true) != YouTubePlaybackObservation.Outcome.Accepted) return
            when (activity.observeAccepted(state)) {
                YouTubePlaybackActivity.Transition.Activate -> registration.activate()
                YouTubePlaybackActivity.Transition.Deactivate -> registration.deactivate()
                YouTubePlaybackActivity.Transition.None -> Unit
            }
        }
        fun close() { registration.close(); session.close(lease) }
    }
}
