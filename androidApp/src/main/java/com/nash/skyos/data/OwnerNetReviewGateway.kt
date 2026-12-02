package com.nash.skyos.data

import com.nash.skyos.ui.model.OwnerNetApproval
import com.nash.skyos.ui.model.OwnerNetApprovalResult
import com.nash.skyos.ui.model.OwnerNetReportList
import com.nash.skyos.ui.model.OwnerNetReview
import com.nash.skyos.ui.model.OwnerNetReviewServing
import kotlinx.serialization.encodeToString
import kotlinx.serialization.json.Json

/** Callable transport is intentionally unbound and disabled. No Firebase initialization or polling. */
class OwnerNetReviewGateway(private val enabled: Boolean = false, private val transport: (suspend (String) -> String)? = null) : OwnerNetReviewServing {
    private val json = Json { ignoreUnknownKeys = true; encodeDefaults = true }
    private suspend fun call(payload: String): String { check(enabled); return requireNotNull(transport).invoke(payload) }
    override suspend fun reports(): OwnerNetReportList {
        if (!enabled) return OwnerNetReportList(1, "unavailable")
        return json.decodeFromString(call("{\"action\":\"list\"}"))
    }
    override suspend fun inspect(reportKey: String): OwnerNetReview =
        json.decodeFromString(call(json.encodeToString(mapOf("action" to "inspect", "reportKey" to reportKey))))
    override suspend fun approve(approval: OwnerNetApproval): OwnerNetApprovalResult = json.decodeFromString(call(json.encodeToString(approval)))
}
