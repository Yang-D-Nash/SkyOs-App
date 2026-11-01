package com.nash.skyos.ui.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Test

class BotComposerTransitionTest {
    @Test
    fun rejectedResponseRestoresEmptyDraftOnly() {
        listOf(BotInteractionPhase.Blocked, BotInteractionPhase.Retryable).forEach { phase ->
            assertEquals("submitted", phase.draftAfterResponse("", "submitted"))
            assertEquals("submitted", phase.draftAfterResponse(" \n\t", "submitted"))
            assertEquals("newer text", phase.draftAfterResponse("newer text", "submitted"))
        }
    }

    @Test
    fun completedAndOtherPhasesDoNotRepopulatePrompt() {
        BotInteractionPhase.entries.filter { it != BotInteractionPhase.Blocked && it != BotInteractionPhase.Retryable }
            .forEach { phase ->
                assertEquals(phase.name, "", phase.draftAfterResponse("", "submitted"))
                assertEquals(phase.name, "newer text", phase.draftAfterResponse("newer text", "submitted"))
            }
    }

    @Test
    fun onlyCompletedAnswersDismissComposer() {
        BotInteractionPhase.entries.forEach { phase ->
            assertEquals(phase.name, phase == BotInteractionPhase.Complete || phase == BotInteractionPhase.FaqAnswer,
                phase.presentsCompletedAnswer)
        }
    }

    @Test
    fun failuresAndFallbacksKeepRecoveryVisible() {
        listOf(BotInteractionPhase.Blocked, BotInteractionPhase.Retryable,
            BotInteractionPhase.Degraded, BotInteractionPhase.OwnerDiagnostic).forEach {
            assertFalse(it.presentsCompletedAnswer)
            assertFalse(it.isBusy)
        }
    }
}
