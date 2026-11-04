package com.nash.skyos.ui.model

import com.nash.skyos.ui.model.SkydownLottiePlaybackAction.Pause
import com.nash.skyos.ui.model.SkydownLottiePlaybackAction.Play
import com.nash.skyos.ui.model.SkydownLottiePlaybackAction.Rest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class SkydownLottiePlaybackPolicyTest {
    private fun SkydownLottiePlaybackPolicy.decision(
        active: Boolean = true,
        visible: Boolean = true,
        foreground: Boolean = true,
        suppressed: Boolean = false,
    ) = decide(active = active, visible = visible, foreground = foreground, suppressed = suppressed)

    @Test fun finiteCompletionDoesNotReplayUntilCueIdentityIsReplaced() {
        val mounted = SkydownLottiePlaybackPolicy(repeats = false)
        assertEquals(Play, mounted.decision().action)
        val completed = mounted.completed()
        assertTrue(completed.finiteConsumed)
        assertEquals(Rest, completed.decision().action)
        assertEquals(Rest, completed.decision(active = false).nextPolicy.decision().action)
        assertEquals(Play, SkydownLottiePlaybackPolicy(repeats = false).decision().action)
    }

    @Test fun finiteStaticPresentationIsConsumedAndDoesNotReplayWhenAllowed() {
        val mounted = SkydownLottiePlaybackPolicy(repeats = false)
        val staticPresentation = mounted.decision(suppressed = true)
        assertEquals(Rest, staticPresentation.action)
        assertTrue(staticPresentation.nextPolicy.finiteConsumed)
        assertEquals(Rest, staticPresentation.nextPolicy.decision().action)
    }

    @Test fun inactiveFinitePresentationCannotAnimateWhenActivatedLater() {
        val inactive = SkydownLottiePlaybackPolicy(repeats = false).decision(active = false)
        assertEquals(Rest, inactive.action)
        assertTrue(inactive.nextPolicy.finiteConsumed)
        assertEquals(Rest, inactive.nextPolicy.decision(active = true).action)
    }

    @Test fun backgroundAndOffscreenDoNotConsumeStaticFinitePresentation() {
        for ((visible, foreground) in listOf(false to true, true to false, false to false)) {
            val hidden = SkydownLottiePlaybackPolicy(repeats = false).decision(
                active = false, visible = visible, foreground = foreground, suppressed = true,
            )
            assertEquals(Pause, hidden.action)
            assertFalse(hidden.nextPolicy.finiteConsumed)
            assertEquals(Play, hidden.nextPolicy.decision().action)
        }
    }

    @Test fun pausedFiniteCueResumesButCompletedCueStaysConsumed() {
        val mounted = SkydownLottiePlaybackPolicy(repeats = false)
        val paused = mounted.decision(foreground = false)
        assertEquals(Pause, paused.action)
        assertEquals(Play, paused.nextPolicy.decision().action)
        val completedPaused = paused.nextPolicy.completed().decision(visible = false)
        assertEquals(Pause, completedPaused.action)
        assertTrue(completedPaused.nextPolicy.finiteConsumed)
        assertEquals(Rest, completedPaused.nextPolicy.decision().action)
    }

    @Test fun loopSurvivesRestPauseResumeAndCompletionWithoutFiniteConsumption() {
        val playing = SkydownLottiePlaybackPolicy(repeats = true).decision()
        assertEquals(Play, playing.action)
        val resting = playing.nextPolicy.decision(suppressed = true)
        assertEquals(Rest, resting.action)
        assertFalse(resting.nextPolicy.finiteConsumed)
        val paused = resting.nextPolicy.decision(foreground = false)
        assertEquals(Pause, paused.action)
        val resumed = paused.nextPolicy.completed().decision()
        assertEquals(Play, resumed.action)
        assertFalse(resumed.nextPolicy.finiteConsumed)
        assertEquals(Play, resumed.nextPolicy.decision(active = false).nextPolicy.decision().action)
    }

    @Test fun decisionsCoverEveryInputCombination() {
        val flags = listOf(false, true)
        for (repeats in flags) for (completed in flags) for (active in flags) {
            for (visible in flags) for (foreground in flags) for (suppressed in flags) {
                val mounted = SkydownLottiePlaybackPolicy(repeats = repeats)
                val policy = if (completed) mounted.completed() else mounted
                val decision = policy.decide(active, visible, foreground, suppressed)
                val expected = when {
                    !visible || !foreground -> Pause
                    !active || suppressed || (!repeats && completed) -> Rest
                    else -> Play
                }
                val consumed = !repeats && (completed || (visible && foreground && (!active || suppressed)))
                assertEquals("$repeats/$completed/$active/$visible/$foreground/$suppressed", expected, decision.action)
                assertEquals(consumed, decision.nextPolicy.finiteConsumed)
            }
        }
    }
}
