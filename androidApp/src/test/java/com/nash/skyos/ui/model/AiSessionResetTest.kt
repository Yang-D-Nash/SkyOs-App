package com.nash.skyos.ui.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class AiSessionResetTest {
    @Test fun productivityResponsesRequireSameAccountGenerationEvenAfterReentry() {
        val original = ProductivityOperationContext("A", 1)
        assertTrue(original.isCurrent("A", 1))
        assertFalse(original.isCurrent("B", 2))
        assertFalse(original.isCurrent("A", 3))
        assertFalse(original.isCurrent(null, 4))
    }
    @Test fun botResetClearsPrivateTextAndFailureButKeepsFeatureGate() {
        val old = AiUiState(draft = "Private draft", errorMessage = "Private diagnostic",
            botPhase = BotInteractionPhase.Streaming, isAiEnabled = false, accountRevision = 2)
        val next = old.forAccountChange(true)
        assertEquals("", next.draft)
        assertNull(next.errorMessage)
        assertNull(next.usageSnapshot)
        assertNull(next.lastDecision)
        assertEquals(BotInteractionPhase.Idle, next.botPhase)
        assertEquals(3L, next.accountRevision)
        assertFalse(next.isAiEnabled)
        assertEquals("Private draft", old.draft)
    }
    @Test fun agentResetClearsAutomationConsentAndPrivateFeedback() {
        val next = AgentUiState(draft = "Private plan", shouldTriggerAutomation = true,
            successMessage = "Old result", tasksErrorMessage = "Old tasks", notesErrorMessage = "Old notes")
            .forAccountChange(true)
        assertEquals("", next.draft)
        assertFalse(next.shouldTriggerAutomation)
        assertNull(next.successMessage)
        assertNull(next.tasksErrorMessage)
        assertNull(next.notesErrorMessage)
        assertTrue(next.tasks.isEmpty() && next.notes.isEmpty())
        assertEquals(AgentInteractionPhase.Idle, next.agentPhase)
    }
    @Test fun firstBindingDoesNotDiscardNewScreenIntentViaRevision() {
        assertEquals(0L, AiUiState().forAccountChange(false).accountRevision)
        assertEquals(0L, AgentUiState().forAccountChange(false).accountRevision)
    }
}
