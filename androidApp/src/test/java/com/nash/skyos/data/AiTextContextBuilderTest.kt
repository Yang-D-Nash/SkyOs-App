package com.nash.skyos.data

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class AiTextContextBuilderTest {
    @Test fun currentQuestionAndNewestWholeMessagesSurviveLongHistory() {
        val question = "Q".repeat(10_000)
        val result = AiTextContextBuilder.build(question, listOf("User: older", "X".repeat(3_000), "Bot: newest"))
        assertTrue(result.length <= AiTextContextBuilder.MaximumRequestCharacters)
        assertTrue(result.endsWith(question))
        assertTrue(result.contains("Bot: newest"))
        assertFalse(result.contains("older"))
        assertFalse(result.contains("XXX"))
    }

    @Test fun historyRemainsChronological() {
        val result = AiTextContextBuilder.build("Current", listOf("User: first", "Bot: second"))
        assertTrue(result.contains("User: first\nBot: second"))
        assertEquals("Current", result.takeLast(7))
    }

    @Test(expected = IllegalArgumentException::class) fun oversizedQuestionIsRejectedNotSilentlyCut() {
        AiTextContextBuilder.build("Q".repeat(10_001), emptyList())
    }
}
