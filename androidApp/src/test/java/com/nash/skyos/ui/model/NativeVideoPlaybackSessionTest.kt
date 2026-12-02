package com.nash.skyos.ui.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/** Actual native checkpoint owner plus a memory position port: no Media3, web, timers or network. */
class NativeVideoPlaybackSessionTest {
    private val url = "https://example.test/work.mp4"
    private val checkpoint = NativeVideoPlaybackCheckpoint()
    private var epoch = 1L
    private fun session(port: MemoryNativePosition) = NativeVideoPlaybackSession(checkpoint, port) { epoch }

    @Test fun sourceDialogAndReturnKeepTheirOwnTimeWithoutAnOldDisposeOverwritingTheLatestPlayer() {
        val source = MemoryNativePosition()
        val first = session(source)
        assertEquals(0L, first.activate("work", url))
        source.show("work", url, 5_100); assertTrue(first.capture())
        val fullscreen = MemoryNativePosition()
        val second = session(fullscreen)
        assertEquals(5_100L, second.activate("work", url))
        fullscreen.show("work", url, 7_400)
        first.close()
        second.close()
        assertEquals(7_400L, session(MemoryNativePosition()).activate("work", url))
    }

    @Test fun changedSourceOrWorkStartsAtZeroAndThereIsNoUnboundedMultiItemHistory() {
        val port = MemoryNativePosition()
        val owner = session(port)
        owner.activate("a", url); port.show("a", url, 8_000); owner.capture()
        assertEquals(0L, owner.activate("a", "https://example.test/new.mp4"))
        port.show("a", "https://example.test/new.mp4", 2_000); owner.capture()
        assertEquals(0L, owner.activate("b", "https://example.test/new.mp4"))
        assertEquals(0L, owner.activate("a", url))
    }

    @Test fun accountAbaRejectsOldActivationCaptureAndDisposalWithoutRebindingToOldData() {
        val oldPort = MemoryNativePosition()
        val old = session(oldPort)
        old.activate("work", url); oldPort.show("work", url, 9_000); old.capture()
        epoch = 3
        val fresh = session(MemoryNativePosition())
        assertEquals(0L, fresh.activate("work", url))
        assertNull(old.activate("other", "https://example.test/other.mp4"))
        assertFalse(old.capture()); old.close()
        assertEquals(0L, session(MemoryNativePosition()).activate("work", url))
    }

    @Test fun confirmedRemovalInvalidatesButUncertainTransportLossKeepsTheLastKnownCheckpoint() {
        val port = MemoryNativePosition()
        val owner = session(port)
        owner.activate("work", url); port.show("work", url, 6_300); owner.capture()
        port.work = null; port.url = null; port.position = 0
        assertFalse(owner.capture())
        assertEquals(6_300L, session(MemoryNativePosition()).activate("work", url))
        checkpoint.invalidate(); owner.close()
        assertEquals(0L, session(MemoryNativePosition()).activate("work", url))
    }

    @Test fun wrongNativeItemCannotClaimTheTimeOfTheActiveExactWorkAndSource() {
        val port = MemoryNativePosition()
        val owner = session(port)
        owner.activate("work", url); port.show("work", url, 3_000); owner.capture()
        port.show("different", url, 19_000)
        assertFalse(owner.capture())
        port.show("work", "https://example.test/changed.mp4", 20_000)
        assertFalse(owner.capture())
        assertEquals(3_000L, session(MemoryNativePosition()).activate("work", url))
    }

    @Test fun completedNativeWorkOffersZeroForANewExplicitReplayWithoutPlayingOrSeekingThePort() {
        val port = MemoryNativePosition()
        val owner = session(port)
        owner.activate("work", url); port.show("work", url, 30_000); port.ended = true
        owner.close()
        assertEquals(0L, session(MemoryNativePosition()).activate("work", url))
        assertEquals(30_000L, port.position)
    }

    @Test fun negativeUnknownTimeDoesNotEraseAnAlreadyCapturedCheckpoint() {
        val port = MemoryNativePosition()
        val owner = session(port)
        owner.activate("work", url); port.show("work", url, 2_400); owner.capture()
        port.position = -1
        assertFalse(owner.capture())
        assertEquals(2_400L, session(MemoryNativePosition()).activate("work", url))
    }

    private class MemoryNativePosition : NativeVideoPositionSource {
        var work: String? = null
        var url: String? = null
        var position = 0L
        var ended = false
        fun show(id: String, source: String, millis: Long) { work = id; url = source; position = millis }
        override fun workID(): String? = work
        override fun source(): String? = url
        override fun positionMillis(): Long = position
        override fun completed(): Boolean = ended
    }
}
