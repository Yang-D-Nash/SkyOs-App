package com.nash.skyos.ui.model

import com.nash.skyos.model.chat.DirectChatAccountEpoch
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class DirectChatAccountEpochTest {
    @Test fun oldAResponseRejectedAfterABA() {
        val session = DirectChatAccountEpoch("A")
        val oldA = requireNotNull(session.capture("A"))
        session.observe("B"); session.observe("A")
        assertFalse(session.accepts("A", oldA))
        assertTrue(session.accepts("A", requireNotNull(session.capture("A"))))
    }
    @Test fun logoutAndSameAccountLoginInvalidateOldResponse() {
        val session = DirectChatAccountEpoch("A")
        val oldA = requireNotNull(session.capture("A"))
        session.observe(null)
        assertNull(session.capture("A"))
        session.observe("A")
        assertFalse(session.accepts("A", oldA))
        assertNotNull(session.capture("A"))
    }
    @Test fun ordinarySameUidNotificationDoesNotInvalidateOperation() {
        val session = DirectChatAccountEpoch("A")
        val a = requireNotNull(session.capture("A"))
        session.observe("A")
        assertTrue(session.accepts("A", a))
        assertFalse(session.accepts("B", a))
    }
}
