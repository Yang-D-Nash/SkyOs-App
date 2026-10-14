package com.nash.skyos.data

import com.google.firebase.functions.FirebaseFunctions
import java.util.UUID
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.tasks.await
import kotlinx.serialization.Serializable

@Serializable
enum class ProjectInquiryService(val wireValue: String) {
    Video("video"), Recording("recording"), Mixing("mixing"), Mastering("mastering"),
    AppDevelopment("app_development"), AiProject("ai_project"), Undecided("undecided"),
}

/** Keep this draft and its ID for uncertain submissions, including across app restarts. */
@Serializable
data class ProjectInquiryDraft(
    val clientRequestId: String = UUID.randomUUID().toString(),
    val service: ProjectInquiryService = ProjectInquiryService.Undecided,
    val name: String = "",
    val email: String = "",
    val description: String = "",
    val scope: String = "",
    val preferredTiming: String = "",
    val budgetNote: String = "",
    val acceptsContact: Boolean = false,
) {
    fun payload(): Map<String, Any> {
        fun text(value: String, max: Int, required: Boolean = false): String = value.trim().also {
            require(it.length <= max && '\u0000' !in it && (!required || it.isNotEmpty()))
        }
        require(Regex("^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$", RegexOption.IGNORE_CASE).matches(clientRequestId))
        require(acceptsContact && (name + email).none { it == '\r' || it == '\n' || it == '\u0000' })
        val contactName = text(name, 120, required = true)
        val contactEmail = text(email, 254, required = true).lowercase(java.util.Locale.ROOT)
        require(Regex("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$").matches(contactEmail))
        return mapOf(
            "kind" to "project_inquiry", "source" to "android_project_inquiry",
            "clientRequestId" to clientRequestId.lowercase(java.util.Locale.ROOT),
            "contact" to mapOf("name" to contactName, "email" to contactEmail, "acceptsContact" to acceptsContact),
            "project" to mapOf(
                "service" to service.wireValue,
                "description" to text(description, 2500, required = true),
                "scope" to text(scope, 500), "preferredTiming" to text(preferredTiming, 160),
                "budgetNote" to text(budgetNote, 160),
            ),
        )
    }
}

@Serializable
data class ProjectInquiryReceipt(val requestId: String, val notificationStatus: String)

/** Opt-in, single-call adapter. No App Check retry wrapper or automatic fallback. */
class ProjectInquiryClient(private val transport: suspend (Map<String, Any>) -> Map<*, *>) {
    constructor(functions: FirebaseFunctions) : this({ payload ->
        functions.getHttpsCallable("submitAppRequest").call(payload).await().data as? Map<*, *>
            ?: error("Unconfirmed project inquiry receipt")
    })

    suspend fun submit(draft: ProjectInquiryDraft): ProjectInquiryReceipt {
        currentCoroutineContext().ensureActive()
        val payload = draft.payload()
        val data = transport(payload)
        currentCoroutineContext().ensureActive()
        val id = data["requestId"] as? String
        check(data["status"] == "received" && id != null && Regex("^project_[0-9a-f]{64}$").matches(id)) {
            "Unconfirmed project inquiry receipt"
        }
        return ProjectInquiryReceipt(id, data["notificationStatus"] as? String ?: "unknown")
    }
}
