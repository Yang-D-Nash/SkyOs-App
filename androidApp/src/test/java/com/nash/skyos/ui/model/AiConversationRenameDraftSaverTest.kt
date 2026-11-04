package com.nash.skyos.ui.model

import com.nash.skyos.ui.component.AiConversationRenameDraftSaver
import org.junit.Assert.assertEquals
import org.junit.Test

class AiConversationRenameDraftSaverTest {
    private val current = AiConversationActionContext("A:3", "same-id")

    @Test fun validSavedInstanceDraftIsStillScopedBeforeDisplayOrWrite() {
        val restored = requireNotNull(AiConversationRenameDraftSaver.restore(listOf(1, "A:1", "same-id", "Private A draft", "Old")))
        assertEquals("Private A draft", restored.text)
        val projected = restored.synchronizing(current, "Current title")
        assertEquals(AiConversationRenameDraft(current, "Current title", "Current title"), projected)
    }

    @Test fun malformedOrOldSavedStateFallsBackWithoutThrowing() {
        val invalid = listOf<Any>("old-string-format", emptyList<String>(), listOf(0, "A:3", "same-id", "Draft", "Old"),
            listOf(1, "A:3", 99, "Draft", "Old"), listOf(1, "A:3", "same-id", 99, "Old"),
            listOf(1, "A:3", "same-id", "Draft", null), listOf(1, " ", "same-id", "Draft", "Old"))
        for (saved in invalid) {
            val restored = requireNotNull(AiConversationRenameDraftSaver.restore(saved))
            assertEquals(AiConversationRenameDraft(), restored)
            assertEquals("Current title", restored.synchronizing(current, "Current title").text)
        }
    }
}
