package com.nash.skyos.ui.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class AiConversationActionContextTest {
    private val a1 = AiConversationActionContext("A:1", "same-id")

    @Test fun unchangedTargetCanConfirmOnlyWhenNotBusy() {
        assertTrue(a1.allows(a1, busy = false))
        assertFalse(a1.allows(a1, busy = true))
        for (invalid in listOf(AiConversationActionContext("", "id"), AiConversationActionContext(" ", "id"),
            AiConversationActionContext("A:1", null), AiConversationActionContext("A:1", " "))) {
            assertFalse(invalid.allows(invalid, busy = false))
        }
    }

    @Test fun accountEpochRoundTripAndSessionChangeRejectOldTarget() {
        assertFalse(a1.allows(AiConversationActionContext("B:2", "same-id"), false))
        assertFalse(a1.allows(AiConversationActionContext("A:3", "same-id"), false))
        assertFalse(a1.allows(AiConversationActionContext("A:1", "other-id"), false))
    }

    @Test fun metadataUpdatesOnlyAnUntouchedDraft() {
        val initial = AiConversationRenameDraft().synchronizing(a1, "Original")
        assertEquals("Remote", initial.synchronizing(a1, "Remote").text)
        val edited = initial.editing("My unfinished title").synchronizing(a1, "Remote")
        assertEquals("My unfinished title", edited.text)
        assertEquals("Original", edited.sourceTitle)
        assertEquals("My unfinished title", edited.synchronizing(a1, "New remote").text)
    }

    @Test fun localRenameResultOnlyUpdatesMatchingContextAndSubmittedText() {
        val submitted = AiConversationRenameDraft().synchronizing(a1, "Old").editing(" New ")
        val applied = submitted.acceptingLocalTitle("New", " New ", a1)
        assertEquals("New", applied.text)
        assertEquals("New", applied.sourceTitle)
        val editedAfterSubmit = submitted.editing("Keep this newer input")
        assertEquals(editedAfterSubmit, editedAfterSubmit.acceptingLocalTitle("New", " New ", a1))
        assertEquals(submitted, submitted.acceptingLocalTitle("New", " New ", AiConversationActionContext("A:3", "same-id")))
    }

    @Test fun changedContextDropsPrivateDraftEvenForIdenticalTitlesAndIds() {
        val privateDraft = AiConversationRenameDraft().synchronizing(a1, "Same").editing("Private")
        val b2 = AiConversationActionContext("B:2", "same-id")
        val next = privateDraft.synchronizing(b2, "Same")
        assertEquals("Same", next.text)
        val a3 = AiConversationActionContext("A:3", "same-id")
        assertEquals("Same", next.editing("B private").synchronizing(a3, "Same").text)
        assertEquals("Same", privateDraft.synchronizing(AiConversationActionContext("A:1", "other-id"), "Same").text)
    }

    @Test fun pendingEchoMatchingDraftCannotRebaseItAndLoseItOnOldEcho() {
        val draft = AiConversationRenameDraft().synchronizing(a1, "Old").editing("New")
        val echoed = draft.synchronizing(a1, "New").synchronizing(a1, "Old")
        assertEquals(draft, echoed)
        assertEquals("Old", echoed.sourceTitle)
    }

    @Test fun returningToSameInputStillRejectsAnOlderAttemptRevision() {
        val submitted = AiConversationRenameDraft().synchronizing(a1, "Old").editing("New")
        val newer = submitted.editing("Newer").editing("New")
        assertEquals(newer, newer.acceptingLocalTitle("New", "New", a1, submitted.editRevision))
        assertTrue(newer.editRevision > submitted.editRevision)
    }

    @Test fun matchingRevisionCanAcceptButRepeatedSameInputDoesNotBumpRevision() {
        val submitted = AiConversationRenameDraft().synchronizing(a1, "Old").editing("New")
        val acknowledged = submitted.acceptingLocalTitle("New", "New", a1, submitted.editRevision)
        assertEquals("New", acknowledged.sourceTitle)
        assertEquals(submitted.editRevision, acknowledged.editRevision)
        assertEquals(submitted.editRevision, submitted.editing("New").editRevision)
    }

    @Test fun explicitConflictRebaseKeepsInputAndRevisionButCannotTouchAnotherContext() {
        val draft = AiConversationRenameDraft().synchronizing(a1, "Old").editing("New")
        val rebased = draft.rebasing("Other device title", a1)
        assertEquals(draft.text, rebased.text)
        assertEquals(draft.editRevision, rebased.editRevision)
        assertEquals("Other device title", rebased.sourceTitle)
        assertEquals(draft, draft.rebasing("Other device title", AiConversationActionContext("A:3", "same-id")))
    }
}
