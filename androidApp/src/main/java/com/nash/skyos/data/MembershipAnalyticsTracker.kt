package com.nash.skyos.data

import android.content.Context
import android.os.Bundle
import com.google.firebase.analytics.FirebaseAnalytics
import com.google.firebase.functions.FirebaseFunctions

class MembershipAnalyticsTracker(
    context: Context,
) {
    private val analytics = FirebaseAnalytics.getInstance(context)
    private val functions = FirebaseFunctions.getInstance("us-central1")

    fun track(
        event: String,
        platform: String = "android",
        reason: String? = null,
        plan: String? = null,
        annual: Boolean? = null,
        surface: String? = null,
        currentPlan: String? = null,
    ) {
        val params = Bundle().apply {
            putString("platform", platform)
            reason?.let { putString("reason", it) }
            plan?.let { putString("plan", it) }
            annual?.let { putString("annual", it.toString()) }
            surface?.let { putString("surface", it) }
            currentPlan?.let { putString("currentPlan", it) }
        }
        analytics.logEvent(event, params)
        if (event !in SERVER_MIRRORED_EVENTS) return
        val payload = hashMapOf<String, Any>(
            "eventName" to event,
            "platform" to platform,
        )
        reason?.let { payload["reason"] = it }
        plan?.let { payload["plan"] = it }
        annual?.let { payload["annual"] = it }
        surface?.let { payload["surface"] = it }
        currentPlan?.let { payload["currentPlan"] = it }
        functions
            .getHttpsCallable("recordAiMembershipEvent")
            .call(payload)
    }

    companion object {
        /**
         * Only the membership funnel is mirrored to the server (owner dashboard); every event still
         * goes to Firebase Analytics. App start, onboarding and signup events cost a function call and
         * a Firestore write each without feeding the dashboard.
         */
        val SERVER_MIRRORED_EVENTS = setOf(
            "membership_open", "membership_reason", "plan_selected", "annual_toggle_changed",
            "purchase_started", "purchase_success", "purchase_cancelled", "restore_success",
            "upgrade_after_warning", "upgrade_after_deny",
        )
    }
}
