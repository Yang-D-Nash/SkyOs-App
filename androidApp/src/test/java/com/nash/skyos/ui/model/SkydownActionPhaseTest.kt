package com.nash.skyos.ui.model

import kotlin.math.pow
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class SkydownActionPhaseTest {
    @Test fun allEnabledAndBusyCombinationsHaveExplicitMeaning() {
        for (enabled in listOf(false, true)) {
            for (loading in listOf(false, true)) {
                val phase = SkydownActionPhase.resolve(enabled, loading)
                assertEquals(enabled && !loading, phase.canActivate)
                assertEquals(enabled || loading, phase.preservesIntentAppearance)
                assertEquals(if (loading) SkydownActionPhase.Busy else if (enabled) {
                    SkydownActionPhase.Ready
                } else SkydownActionPhase.Unavailable, phase)
            }
        }
    }

    @Test fun busyNeverBecomesClickableEvenWhenCallerDisablesAtTheSameTime() {
        for (enabled in listOf(false, true)) {
            val phase = SkydownActionPhase.resolve(enabled, isLoading = true)
            assertFalse(phase.canActivate)
            assertTrue(phase.preservesIntentAppearance)
        }
    }

    @Test fun returningFromBusyDoesNotLatchTheActionOrEnableAnUnavailableAction() {
        assertTrue(SkydownActionPhase.resolve(true, false).canActivate)
        assertFalse(SkydownActionPhase.resolve(true, true).canActivate)
        assertFalse(SkydownActionPhase.resolve(false, false).canActivate)
        assertTrue(SkydownActionPhase.resolve(true, false).canActivate)
    }

    @Test fun darkAndLightFillExamplesChooseActualContrastingLabels() {
        assertTrue(SkydownActionPhase.labelUsesWhite(0f, 0f, 0f))
        assertFalse(SkydownActionPhase.labelUsesWhite(1f, 1f, 1f))
        assertTrue(SkydownActionPhase.labelUsesWhite(0f, 0f, 1f))
        assertFalse(SkydownActionPhase.labelUsesWhite(1f, 1f, 0f))
    }

    @Test fun opaqueSrgbGridUsesAtLeastFourPointFiveContrast() {
        var samples = 0
        for (red in 0..255 step 17) for (green in 0..255 step 17) for (blue in 0..255 step 17) {
            val rgb = listOf(red, green, blue).map { it / 255.0 }
            val linear = rgb.map { if (it <= 0.04045) it / 12.92 else ((it + 0.055) / 1.055).pow(2.4) }
            val luminance = linear.zip(listOf(0.2126, 0.7152, 0.0722)).sumOf { it.first * it.second }
            val white = SkydownActionPhase.labelUsesWhite(rgb[0].toFloat(), rgb[1].toFloat(), rgb[2].toFloat())
            val contrast = if (white) 1.05 / (luminance + 0.05) else (luminance + 0.05) / 0.05
            assertTrue("Unreadable opaque sRGB sample: $rgb", contrast >= 4.5)
            samples += 1
        }
        assertEquals(4096, samples)
    }
}
