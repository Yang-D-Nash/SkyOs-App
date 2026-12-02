package com.nash.skyos.ui.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class ChatWorkspaceInteractionTest {
    @Test fun leaveKeepsDraftsAndRejectsChangedContextsAndBusyWrites() {
        val origin = ChatWorkspaceContext("report", 0)
        for (draft in listOf("", " ", "checked", "😀".repeat(250))) for (busy in listOf(false, true)) {
            assertEquals(if (busy) ChatWorkspaceLeaveRequest.Outcome.Blocked else if (draft.isEmpty()) ChatWorkspaceLeaveRequest.Outcome.Leave else ChatWorkspaceLeaveRequest.Outcome.ConfirmDiscard,
                ChatWorkspaceLeaveRequest.outcome(draft, busy))
            val request = ChatWorkspaceLeaveRequest(origin, draft)
            for (current in listOf(origin, ChatWorkspaceContext("other", 0), ChatWorkspaceContext("report", 1), ChatWorkspaceContext("report", 2))) {
                assertEquals(!busy && current == origin, request.canDiscard(current, draft, busy))
                assertFalse(request.canDiscard(current, draft + "new", busy))
            }
        }
    }
    @Test fun moderationCapturesExactReportRevisionAndUTF16BoundedNote() {
        val origin = ChatWorkspaceContext("report", 0)
        for (note in listOf("", " ", "checked", "a".repeat(500), "a".repeat(501), "😀".repeat(250), "😀".repeat(251)))
            for (busy in listOf(false, true)) for (status in listOf("open", "resolved", "unknown")) for (decision in listOf("dismiss", "suspend", "other")) {
                val prepared = ChatModerationDecision.prepare(origin, 3, status, decision, note, busy)
                val valid = !busy && status == "open" && decision != "other" && note.isNotBlank() && note.length <= 500
                assertEquals(valid, prepared != null)
                prepared?.let {
                    assertTrue(it.isCurrent(origin, 3, "open", note, false))
                    assertFalse(it.isCurrent(origin, 4, "open", note, false))
                    assertFalse(it.isCurrent(origin, 3, "resolved", note, false))
                    assertFalse(it.isCurrent(origin, 3, "open", note + "new", false))
                    assertFalse(it.isCurrent(ChatWorkspaceContext("report", 2), 3, "open", note, false))
                }
            }
        assertNull(ChatModerationDecision.prepare(ChatWorkspaceContext("", 0), 0, "open", "dismiss", "x", false))
        assertNull(ChatModerationDecision.prepare(origin, -1, "open", "dismiss", "x", false))
        assertFalse(ChatWorkspaceLeaveRequest(origin, "é").canDiscard(origin, "e\u0301", false))
        assertFalse(ChatModerationDecision.prepare(origin, 3, "open", "dismiss", "é", false)!!.isCurrent(origin, 3, "open", "e\u0301", false))
        assertNotEquals(ChatWorkspaceContext("é", 0), ChatWorkspaceContext("e\u0301", 0))
    }
    @Test fun unknownSupportStatesNeverOfferCloseOrAssignment() {
        for (status in listOf("requested", "assigned", "in_progress", "closed", "", "future"))
            assertEquals(status in listOf("requested", "assigned", "in_progress"), SupportRequestActions.canManage(status))
    }
}
