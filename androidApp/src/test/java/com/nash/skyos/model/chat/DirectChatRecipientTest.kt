package com.nash.skyos.model.chat

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Test

class DirectChatRecipientTest {
    @Test fun copiedHandleIsNormalizedLocallyWithoutChangingInput() {
        val draft = " \n@Test_User\t"
        assertEquals("test_user", DirectChatRecipient.normalized(draft))
        assertNull(DirectChatRecipient.issue(draft, "owner_22"))
        assertEquals(" \n@Test_User\t", draft)
    }

    @Test fun invalidAndBoundaryHandlesUseExistingValidation() {
        listOf("", "abc", "_abcd", "@@abcd", "ab cd", "café", "ab😀cd", "a".repeat(25))
            .forEach { assertNotNull(it, DirectChatRecipient.issue(it, null)) }
        listOf("a123", "a".repeat(24)).forEach { assertNull(DirectChatRecipient.issue(it, null)) }
    }

    @Test fun ownHandleCannotBeRequestedUnderDifferentSpelling() {
        val issue = DirectChatRecipient.issue(" @OWNER_22 ", "owner_22")
        assertNotNull(issue)
        assertEquals(issue, DirectChatRecipient.issue("owner_22", " @Owner_22 "))
    }
}
