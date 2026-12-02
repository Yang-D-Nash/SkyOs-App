package com.nash.skyos.ui.model

import org.junit.Assert.assertEquals
import org.junit.Test

class YouTubePlayerLoadPresentationTest {
    @Test fun allFlagCombinationsRespectErrorAndReadyPriority() {
        for (loading in listOf(false, true)) for (slow in listOf(false, true)) for (failed in listOf(false, true)) {
            val state = YouTubePlayerLoadPresentation.resolve(loading, slow, failed)
            val expected = when {
                failed -> YouTubePlayerLoadPresentation.Failed
                !loading -> YouTubePlayerLoadPresentation.Ready
                slow -> YouTubePlayerLoadPresentation.Slow
                else -> YouTubePlayerLoadPresentation.Loading
            }
            assertEquals(expected, state)
            assertEquals(failed || loading && slow, state.showsRecovery)
        }
    }
    @Test fun explicitRetryStartsLoadingAndStaleSlowDoesNotOverrideReady() {
        assertEquals(YouTubePlayerLoadPresentation.Loading, YouTubePlayerLoadPresentation.resolve(true, false, false))
        assertEquals(YouTubePlayerLoadPresentation.Ready, YouTubePlayerLoadPresentation.resolve(false, true, false))
    }
}
