package com.nash.skyos.ui.model

/** Pure notice decisions; no feature requests, saved actions or billing state are changed. */
internal data class AiRequestNoticePresentation(val activity: Activity, val allowsDetailsCollapse: Boolean) {
    enum class Activity { Pending, Guidance, Attention, StaticMark }

    companion object {
        fun resolve(loading: Boolean, warning: Boolean, failed: Boolean, needsApproval: Boolean): AiRequestNoticePresentation {
            val activity = when {
                failed -> Activity.Attention
                needsApproval -> Activity.Guidance
                loading -> Activity.Pending
                else -> Activity.StaticMark
            }
            return AiRequestNoticePresentation(activity, loading && !warning && !failed && !needsApproval)
        }
    }
}
