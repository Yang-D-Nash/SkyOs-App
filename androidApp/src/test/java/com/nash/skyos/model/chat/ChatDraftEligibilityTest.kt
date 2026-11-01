package com.nash.skyos.model.chat

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class ChatDraftEligibilityTest {
    @Test fun supportAllowsInclusiveBoundaries() {
        assertTrue(ChatDraftEligibility.support("a".repeat(120), "b".repeat(2000), false))
        assertFalse(ChatDraftEligibility.support("a".repeat(121), "b", false))
        assertFalse(ChatDraftEligibility.support("a", "b".repeat(2001), false))
    }
    @Test fun emojiUseTransportLengthNotGraphemeCount() {
        assertTrue(ChatDraftEligibility.support("😀".repeat(60), "😀".repeat(1000), false))
        assertFalse(ChatDraftEligibility.support("😀".repeat(61), "b", false))
        assertFalse(ChatDraftEligibility.support("a", "😀".repeat(1001), false))
        assertTrue(ChatDraftEligibility.operationReason("😀".repeat(150), false))
        assertFalse(ChatDraftEligibility.operationReason("😀".repeat(151), false))
    }
    @Test fun blankDraftsNeverBecomeEligible() {
        for (blank in listOf("", " \n\t", "\u00a0")) {
            assertFalse(ChatDraftEligibility.support(blank, "b", false))
            assertFalse(ChatDraftEligibility.support("a", blank, false))
            assertFalse(ChatDraftEligibility.operationReason(blank, false))
        }
    }
    @Test fun activeRequestDisablesResubmissionWithoutChangingDraft() {
        val title = "a"; val details = "b"; val note = "Reason"
        assertFalse(ChatDraftEligibility.support(title, details, true))
        assertFalse(ChatDraftEligibility.operationReason(note, true))
        assertTrue(ChatDraftEligibility.support(title, details, false))
        assertTrue(ChatDraftEligibility.operationReason(note, false))
    }
    @Test fun reasonsObserveInclusiveLimit() {
        assertTrue(ChatDraftEligibility.operationReason("x".repeat(300), false))
        assertFalse(ChatDraftEligibility.operationReason("x".repeat(301), false))
    }
}
