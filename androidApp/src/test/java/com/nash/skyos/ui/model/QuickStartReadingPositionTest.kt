package com.nash.skyos.ui.model

import com.nash.skyos.ui.help.quickStartReadingPage
import org.junit.Assert.assertEquals
import org.junit.Test

class QuickStartReadingPositionTest {
    @Test fun restoredPageIsClampedAfterCatalogChange() {
        assertEquals(2, quickStartReadingPage(12, 3))
        assertEquals(0, quickStartReadingPage(-1, 3))
        assertEquals(1, quickStartReadingPage(1, 3))
        assertEquals(2, quickStartReadingPage(Int.MAX_VALUE, 3))
        assertEquals(0, quickStartReadingPage(Int.MIN_VALUE, 3))
    }
    @Test fun emptyAndSingleTopicRemainSafe() {
        assertEquals(0, quickStartReadingPage(12, 0))
        assertEquals(0, quickStartReadingPage(12, -1))
        assertEquals(0, quickStartReadingPage(12, 1))
    }
}
