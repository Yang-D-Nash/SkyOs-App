package com.nash.skyos.ui.model

import com.nash.skyos.ui.model.DirectChatInboxPresentation.Empty
import com.nash.skyos.ui.model.DirectChatInboxPresentation.NoResults
import com.nash.skyos.ui.model.DirectChatInboxPresentation.Unavailable
import com.nash.skyos.ui.model.DirectChatInboxPresentation.Working
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Test

class DirectChatInboxPresentationTest {
    @Test fun actualWorkAndFailureHavePriorityOverEmptySearch() {
        val expected = listOf(Empty, NoResults, Unavailable, Unavailable, Working, Working, Working, Working)
        expected.forEachIndexed { flags, value ->
            assertEquals(value, DirectChatInboxPresentation.resolve(flags and 4 != 0, flags and 2 != 0, flags and 1 != 0))
        }
    }

    @Test fun onlyReadyEmptyWindowCanOfferComposeAndOnlyNoResultsOffersClear() {
        DirectChatInboxPresentation.entries.forEach { mode ->
            assertEquals(mode == Empty, mode.canCompose(true))
            assertFalse(mode.canCompose(false))
            assertEquals(mode == NoResults, mode.canClearSearch)
        }
    }

    @Test fun retryDoesNotTurnAnExistingQueryIntoAnEmptyInbox() {
        val sequence = listOf(DirectChatInboxPresentation.resolve(false, true, true),
            DirectChatInboxPresentation.resolve(true, true, true), DirectChatInboxPresentation.resolve(false, false, true))
        assertEquals(listOf(Unavailable, Working, NoResults), sequence)
    }
}
