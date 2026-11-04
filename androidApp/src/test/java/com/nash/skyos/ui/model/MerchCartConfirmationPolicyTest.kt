package com.nash.skyos.ui.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class MerchCartConfirmationPolicyTest {
    @Test fun initialOrRemountedAddedIsStatic() {
        val restored = MerchCartConfirmationPolicy().appear(isAdded = true)
        assertFalse(restored.allowsAnimation(isAdded = true))
        assertFalse(restored.observe(isAdded = true).allowsAnimation(isAdded = true))
    }

    @Test fun synchronousIdleToAddedDoesNotRequireAnObservedAddingFrame() {
        val idle = MerchCartConfirmationPolicy().appear(isAdded = false)
        assertFalse(idle.allowsAnimation(isAdded = false))
        assertTrue(idle.observe(isAdded = true).allowsAnimation(isAdded = true))
    }

    @Test fun nonAddedFailureOrSelectionResetArmsTheNextLocalSuccess() {
        val restored = MerchCartConfirmationPolicy().appear(isAdded = true)
        val reset = restored.observe(isAdded = false)
        assertFalse(reset.allowsAnimation(isAdded = false))
        assertTrue(reset.observe(isAdded = true).allowsAnimation(isAdded = true))
    }

    @Test fun repeatedAddedDoesNotResetTheMountedFinitePlayer() {
        val gate = MerchCartConfirmationPolicy().appear(isAdded = false).observe(isAdded = true)
        val playing = SkydownLottiePlaybackPolicy(repeats = false).decide(
            active = gate.allowsAnimation(isAdded = true), visible = true, foreground = true, suppressed = false)
        assertEquals(SkydownLottiePlaybackAction.Play, playing.action)
        val completed = playing.nextPolicy.completed()
        val unchanged = gate.observe(isAdded = true)
        assertEquals(gate, unchanged)
        assertEquals(SkydownLottiePlaybackAction.Rest, completed.decide(
            active = unchanged.allowsAnimation(isAdded = true), visible = true, foreground = true, suppressed = false).action)
    }

    @Test fun leavingAndReturningWithAddedDisarmsAnUnfinishedCue() {
        val playing = MerchCartConfirmationPolicy().appear(isAdded = false).observe(isAdded = true)
        val hidden = playing.disappear()
        assertFalse(hidden.allowsAnimation(isAdded = true))
        assertFalse(hidden.appear(isAdded = true).allowsAnimation(isAdded = true))
    }

    @Test fun hiddenChangesCannotArmAReturningAddedPresentation() {
        val hidden = MerchCartConfirmationPolicy().appear(isAdded = false).disappear()
            .observe(isAdded = false).observe(isAdded = true)
        assertFalse(hidden.allowsAnimation(isAdded = true))
        assertFalse(hidden.appear(isAdded = true).allowsAnimation(isAdded = true))
        assertTrue(hidden.appear(isAdded = false).observe(isAdded = true).allowsAnimation(isAdded = true))
    }

    @Test fun aRepeatedAppearanceOfAddedAlwaysDisarms() {
        val playing = MerchCartConfirmationPolicy().appear(isAdded = false).observe(isAdded = true)
        assertTrue(playing.allowsAnimation(isAdded = true))
        assertFalse(playing.appear(isAdded = true).allowsAnimation(isAdded = true))
    }
}
