package com.nash.skyos.ui.model

import com.nash.skyos.data.MediaPlaybackArbitrator
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class MediaPlaybackArbitratorTest {
    @Test fun repeatActivationAndClosedOwnersHaveNoEffectAndOldDeactivationCannotClearWinner() {
        val arbitration = MediaPlaybackArbitrator()
        val events = mutableListOf<String>()
        lateinit var first: MediaPlaybackArbitrator.Registration
        first = arbitration.register { events += "pause-A"; first.deactivate() }
        val second = arbitration.register { events += "pause-B" }
        val third = arbitration.register { events += "pause-C" }
        first.activate(); first.activate()
        assertTrue(events.isEmpty())
        second.activate(); second.activate()
        assertEquals(listOf("pause-A"), events)
        first.close(); first.activate(); first.deactivate()
        third.activate()
        assertEquals(listOf("pause-A", "pause-B"), events)
        second.close(); third.close()
        first.activate(); second.activate(); third.activate()
        assertEquals(2, events.size)
    }
}
