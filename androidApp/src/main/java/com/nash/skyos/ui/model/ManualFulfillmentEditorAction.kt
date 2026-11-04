package com.nash.skyos.ui.model

internal data class ManualFulfillmentEditorContext(val orderID: String, val epoch: String)
internal enum class ManualFulfillmentEditorIntent { Close, Reload }

/** UI intent only. Financial/status authority remains in the existing feature and server. */
internal data class ManualFulfillmentEditorAction(
    val context: ManualFulfillmentEditorContext,
    val intent: ManualFulfillmentEditorIntent,
) {
    companion object {
        fun consume(
            pending: ManualFulfillmentEditorAction?, current: ManualFulfillmentEditorContext,
            busy: Boolean, invalidated: Boolean,
        ): ManualFulfillmentEditorIntent? = pending?.takeIf {
            !busy && !invalidated && current.orderID.isNotBlank() && current.epoch.isNotBlank() && it.context == current
        }?.intent
    }
}
