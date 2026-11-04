package com.nash.skyos.ui.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class ManualFulfillmentEditorActionTest {
    private val context = ManualFulfillmentEditorContext("order-A", "editor-1")

    @Test fun onlyTheCurrentTargetMayConfirmCloseOrReload() {
        for (intent in ManualFulfillmentEditorIntent.entries) {
            val pending = ManualFulfillmentEditorAction(context, intent)
            assertEquals(intent, ManualFulfillmentEditorAction.consume(pending, context, busy = false, invalidated = false))
            assertNull(ManualFulfillmentEditorAction.consume(pending, context.copy(orderID = "order-B"), false, false))
        }
    }

    @Test fun sameOrderAfterAnotherEditorEpochCannotReviveAnOldIntent() {
        val old = ManualFulfillmentEditorAction(context, ManualFulfillmentEditorIntent.Reload)
        assertNull(ManualFulfillmentEditorAction.consume(old, context.copy(epoch = "editor-3"), false, false))
        assertNull(ManualFulfillmentEditorAction.consume(old, ManualFulfillmentEditorContext("order-B", "editor-2"), false, false))
    }

    @Test fun latestBusyOrInvalidationRejectsThePendingConfirmation() {
        val pending = ManualFulfillmentEditorAction(context, ManualFulfillmentEditorIntent.Close)
        assertNull(ManualFulfillmentEditorAction.consume(pending, context, busy = true, invalidated = false))
        assertNull(ManualFulfillmentEditorAction.consume(pending, context, busy = false, invalidated = true))
        assertNull(ManualFulfillmentEditorAction.consume(pending, context, busy = true, invalidated = true))
    }

    @Test fun aConsumedOrMissingIntentNeverFallsThroughToReload() {
        var pending: ManualFulfillmentEditorAction? = ManualFulfillmentEditorAction(context, ManualFulfillmentEditorIntent.Close)
        val accepted = ManualFulfillmentEditorAction.consume(pending, context, false, false)
        pending = null // The UI clears its pending slot before dispatching the accepted action.
        assertEquals(ManualFulfillmentEditorIntent.Close, accepted)
        assertNull(ManualFulfillmentEditorAction.consume(pending, context, false, false))
    }

    @Test fun blankTargetOrEpochIsNeverAnActionableConfirmation() {
        for (invalid in listOf(context.copy(orderID = "  "), context.copy(epoch = "\t"))) {
            assertNull(ManualFulfillmentEditorAction.consume(
                ManualFulfillmentEditorAction(invalid, ManualFulfillmentEditorIntent.Reload), invalid, false, false))
        }
    }
}
