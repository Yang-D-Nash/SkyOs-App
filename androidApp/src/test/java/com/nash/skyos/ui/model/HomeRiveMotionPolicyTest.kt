package com.nash.skyos.ui.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class HomeRiveMotionPolicyTest {
    @Test
    fun everyLifecycleAndSuppressionCombinationGatesInitializationPlaybackAndLayerTogether() {
        for (bits in 0 until 32) {
            val enabled = bits and 1 != 0
            val visible = bits and 2 != 0
            val foreground = bits and 4 != 0
            val reduceMotion = bits and 8 != 0
            val lowPower = bits and 16 != 0
            val decision = HomeRiveMotionPolicy.resolve(enabled, visible, foreground, reduceMotion, lowPower)
            val allowed = enabled && visible && foreground && !reduceMotion && !lowPower
            assertEquals("combination=$bits", HomeRiveMotionDecision(allowed, allowed, allowed), decision)
        }
    }

    @Test
    fun pausedPresentationCannotLeavePressedInputActive() {
        val paused = HomeRiveInputs.presentation(pressed = true, lightTheme = true, active = false)
        assertFalse(paused.pressed)
        assertFalse(paused.active)
        assertTrue(paused.lightTheme)
        assertTrue(HomeRiveInputs.presentation(true, false, true).pressed)
    }

    @Test
    fun firstBindingSendsExactlyTheThreeAuthoredBooleans() {
        val initial = HomeRiveInputs.presentation(pressed = false, lightTheme = false, active = true)
        assertEquals(listOf("pressed" to false, "lightTheme" to false, "active" to true),
            initial.changesSince(null))
        assertTrue(initial.changesSince(initial).isEmpty())
    }

    @Test
    fun propertyUpdatesAreDeltasWithoutReinitializingThePlayer() {
        val initial = HomeRiveInputs.presentation(false, false, true)
        val pressed = HomeRiveInputs.presentation(true, false, true)
        assertEquals(listOf("pressed" to true), pressed.changesSince(initial))
        val stopped = HomeRiveInputs.presentation(true, true, false)
        assertEquals(listOf("pressed" to false, "lightTheme" to true, "active" to false),
            stopped.changesSince(pressed))
        assertEquals(listOf("active" to true), HomeRiveInputs.presentation(false, true, true).changesSince(stopped))
    }
}
