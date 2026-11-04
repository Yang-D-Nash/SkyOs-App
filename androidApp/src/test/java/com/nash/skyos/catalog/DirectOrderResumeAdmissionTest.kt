package com.nash.skyos.catalog

import com.nash.skyos.model.catalog.DirectOrderResumeAdmission
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class DirectOrderResumeAdmissionTest {
    @Test fun oldABAReturnAndForeignRequestOrOwnerAreRejected() {
        for (epoch in listOf("B-2", "A-3")) assertFalse(DirectOrderResumeAdmission.allows(
            "request", "request", "A-1", epoch, "A", "A", false, false))
        assertFalse(DirectOrderResumeAdmission.allows("request", "other", "A-3", "A-3", "A", "A", false, false))
        assertFalse(DirectOrderResumeAdmission.allows("request", "request", "A-3", "A-3", "A", "B", false, false))
    }
    @Test fun freshExplicitActionRequiresIdleUnblockedContext() {
        assertTrue(DirectOrderResumeAdmission.allows("request", "request", "A-3", "A-3", "A", "A", false, false))
        assertFalse(DirectOrderResumeAdmission.allows("request", "request", "A-3", "A-3", "A", "A", true, false))
        assertFalse(DirectOrderResumeAdmission.allows("request", "request", "A-3", "A-3", "A", "A", false, true))
        assertFalse(DirectOrderResumeAdmission.allows("", "", "A-3", "A-3", "A", "A", false, false))
    }
}
