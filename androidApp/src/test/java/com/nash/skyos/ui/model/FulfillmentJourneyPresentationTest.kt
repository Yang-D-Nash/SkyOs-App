package com.nash.skyos.ui.model

import org.junit.Assert.assertEquals
import org.junit.Test

class FulfillmentJourneyPresentationTest {
    @Test fun exhaustiveSavedDraftLoadingAndUnknownStatesStayDistinct() {
        val stages = listOf("preparing", "ordered", "shipped", "completed")
        val drafts = stages + listOf("", "legacy")
        for (saved in listOf(null) + drafts) for (draft in drafts) for (loaded in listOf(false, true)) {
            val subject = FulfillmentJourneyPresentation(saved, draft, loaded)
            for (stage in drafts) {
                val expected = when {
                    stage !in stages -> FulfillmentJourneyPresentation.Cue.Neutral
                    stage == saved -> FulfillmentJourneyPresentation.Cue.Saved
                    loaded && stage == draft -> FulfillmentJourneyPresentation.Cue.Draft
                    else -> FulfillmentJourneyPresentation.Cue.Neutral
                }
                assertEquals(expected, subject.cue(stage))
            }
            assertEquals(when {
                !loaded -> "unavailable"
                draft in stages && saved in stages -> draft
                else -> "unknown"
            }, subject.guidance)
        }
        assertEquals(stages, FulfillmentJourneyPresentation.stages)
    }
}
