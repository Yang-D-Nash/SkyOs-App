package com.nash.skyos.ui.model

import com.nash.skyos.ui.model.AiReplyActivityPresentation.Hidden
import com.nash.skyos.ui.model.AiReplyActivityPresentation.Partial
import com.nash.skyos.ui.model.AiReplyActivityPresentation.Recorded
import com.nash.skyos.ui.model.AiReplyActivityPresentation.Waiting
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Test

class AiReplyActivityPresentationTest {
    @Test fun allFlagCombinationsMatchTheExplicitIOSPresentationTable() {
        val expected = listOf(Hidden, Hidden, Hidden, Hidden, Hidden, Hidden, Hidden, Hidden,
            Hidden, Recorded, Hidden, Recorded, Waiting, Waiting, Partial, Waiting)
        expected.forEachIndexed { flags, value ->
            val actual = AiReplyActivityPresentation.resolve(flags and 8 != 0, flags and 4 != 0,
                flags and 2 != 0, flags and 1 != 0)
            assertEquals("flags=$flags", value, actual)
            assertEquals(value == Waiting, actual.animates)
            assertEquals(value == Waiting || value == Recorded, actual.isPlaceholder)
        }
    }

    @Test fun streamToTextToCompletionHasNoCompletionAnimation() {
        val phases = listOf(
            AiReplyActivityPresentation.resolve(true, true, false, false),
            AiReplyActivityPresentation.resolve(true, true, true, false),
            AiReplyActivityPresentation.resolve(true, false, true, false),
        )
        assertEquals(listOf(Waiting, Partial, Hidden), phases)
        assertFalse(phases.last().animates)
    }

    @Test fun restoredProgressAndUserMessagesMustNotPretendToBeLive() {
        val restored = AiReplyActivityPresentation.resolve(true, false, false, true)
        assertEquals(Recorded, restored)
        assertFalse(restored.animates)
        assertEquals(Hidden, AiReplyActivityPresentation.resolve(false, true, false, true))
    }
}
