package com.nash.skyos.data

import org.junit.Assert.assertEquals
import org.junit.Test

class HomeMediaPriorityTest {
    @Test fun availableContentWinsOverTimeOfDay() {
        assertEquals(HomeMediaPriority.Video, HomeMediaPriority.choose(false, true, 8))
        assertEquals(HomeMediaPriority.Music, HomeMediaPriority.choose(true, false, 20))
    }

    @Test fun clockOnlyBreaksTiesAndEmptyStateIsDeterministic() {
        assertEquals(HomeMediaPriority.Music, HomeMediaPriority.choose(true, true, 11))
        assertEquals(HomeMediaPriority.Video, HomeMediaPriority.choose(true, true, 12))
        assertEquals(HomeMediaPriority.Music, HomeMediaPriority.choose(false, false, 20))
    }
}
