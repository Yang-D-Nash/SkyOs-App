package com.nash.skyos.ui.model

import com.nash.skyos.ui.model.AiRequestNoticePresentation.Activity.Attention
import com.nash.skyos.ui.model.AiRequestNoticePresentation.Activity.Guidance
import com.nash.skyos.ui.model.AiRequestNoticePresentation.Activity.Pending
import com.nash.skyos.ui.model.AiRequestNoticePresentation.Activity.StaticMark
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class AiRequestNoticePresentationTest {
    @Test fun allNoticeFlagCombinationsPreserveCriticalTextVisibility() {
        val expected = listOf(StaticMark, Guidance, Attention, Attention, StaticMark, Guidance, Attention, Attention,
            Pending, Guidance, Attention, Attention, Pending, Guidance, Attention, Attention)
        expected.forEachIndexed { flags, activity ->
            val presentation = AiRequestNoticePresentation.resolve(loading = flags and 8 != 0,
                warning = flags and 4 != 0, failed = flags and 2 != 0, needsApproval = flags and 1 != 0)
            assertEquals("flags=$flags", activity, presentation.activity)
            assertEquals("Only neutral real work may collapse its explanation: flags=$flags",
                flags == 8, presentation.allowsDetailsCollapse)
        }
    }

    @Test fun approvalAndErrorsNeverRemainAHiddenLoadingNotice() {
        val approval = AiRequestNoticePresentation.resolve(true, false, false, true)
        assertEquals(Guidance, approval.activity)
        assertFalse(approval.allowsDetailsCollapse)
        val failed = AiRequestNoticePresentation.resolve(true, true, true, true)
        assertEquals(Attention, failed.activity)
        assertFalse(failed.allowsDetailsCollapse)
        val loading = AiRequestNoticePresentation.resolve(true, false, false, false)
        assertEquals(Pending, loading.activity)
        assertTrue(loading.allowsDetailsCollapse)
    }

    @Test fun completedOrDiagnosticInformationIsVisibleWithoutSuccessCue() {
        val result = AiRequestNoticePresentation.resolve(false, false, false, false)
        assertEquals(StaticMark, result.activity)
        assertFalse(result.allowsDetailsCollapse)
        val reconnect = AiRequestNoticePresentation.resolve(false, true, false, false)
        assertEquals(StaticMark, reconnect.activity)
        assertFalse(reconnect.allowsDetailsCollapse)
    }
}
