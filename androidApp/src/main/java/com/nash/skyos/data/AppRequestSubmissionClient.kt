package com.nash.skyos.data

import com.google.firebase.functions.FirebaseFunctions
import com.nash.skyos.R

data class ProductionConsultationSubmission(
    val clientSegmentId: String,
    val projectTypeId: String,
    val shootDays: Int,
    val selectedExtraIds: List<String>,
    val totalPrice: Int,
    val contactName: String,
    val contactEmail: String,
    val contactCompany: String,
    val contactPhone: String,
    val contactMessage: String,
)

data class AppRequestSubmissionResult(
    val requestId: String,
    val status: String,
    val notificationStatus: String,
)

class AppRequestSubmissionClient(
    private val functions: FirebaseFunctions = FirebaseFunctions.getInstance("us-central1"),
) {
    suspend fun submitProductionPackage(
        id: String,
        version: String,
        requestId: String,
        fields: Map<String, String>,
    ): String {
        check(AppNetworkMonitor.isOnline.value)
        val payload = mapOf(
                "kind" to "production_package_inquiry", "source" to "android_production_package",
                "packageId" to id, "catalogVersion" to version,
                "clientRequestId" to requestId, "fields" to fields,
        )
        val result = if (StoreVerifiedProductionSubmission.required()) {
            StoreVerifiedProductionSubmission(functions).submit(payload)
        } else {
            functions.callWithAppCheckRetry(functionName = "submitAppRequest", payload = payload)
        }
        return (result.data as? Map<*, *>)?.get("requestId") as? String
            ?: error("Keine Referenz-ID")
    }

    suspend fun submitProductionConsultation(
        submission: ProductionConsultationSubmission,
    ): AppRequestSubmissionResult {
        if (!AppNetworkMonitor.isOnline.value) {
            error(AppTextResolver.string(R.string.production_calculator_error_offline))
        }

        val response = functions.callWithAppCheckRetry(
            functionName = "submitAppRequest",
            payload = mapOf(
                "kind" to "production_consultation",
                "source" to "android_video_calculator",
                "contact" to mapOf(
                    "name" to submission.contactName,
                    "email" to submission.contactEmail,
                    "company" to submission.contactCompany,
                    "phone" to submission.contactPhone,
                    "message" to submission.contactMessage,
                    "acceptsContact" to true,
                ),
                "quote" to mapOf(
                    "clientSegmentId" to submission.clientSegmentId,
                    "projectTypeId" to submission.projectTypeId,
                    "shootDays" to submission.shootDays,
                    "extras" to submission.selectedExtraIds.map { extraId ->
                        mapOf("id" to extraId)
                    },
                    "totalPrice" to submission.totalPrice,
                ),
            ),
        )

        val data = response.data as? Map<*, *>
            ?: error(AppTextResolver.string(R.string.production_calculator_error_response))
        return AppRequestSubmissionResult(
            requestId = data["requestId"] as? String
                ?: error(AppTextResolver.string(R.string.production_calculator_error_response)),
            status = (data["status"] as? String).orEmpty(),
            notificationStatus = (data["notificationStatus"] as? String).orEmpty(),
        )
    }
}
