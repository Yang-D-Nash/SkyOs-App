package com.nash.skyos.data.repository

import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.functions.FirebaseFunctions
import com.google.firebase.functions.FirebaseFunctionsException
import com.nash.skyos.data.callWithAppCheckRetry
import com.nash.skyos.model.chat.ChatAdministrationRepository
import com.nash.skyos.model.chat.ChatOperations
import com.nash.skyos.model.chat.ChatPage
import com.nash.skyos.model.chat.ChatReport
import com.nash.skyos.model.chat.ChatReportExcerpt
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import com.nash.skyos.data.AppSessionStore
import com.skydown.shared.model.isPlatformOwner

/** Owner-only server APIs; never queries arbitrary conversations. */
class FirebaseChatAdministrationRepository(private val uid: String) : ChatAdministrationRepository {
    private var accessChanged: (() -> Unit)? = null
    override fun observeAccessChanges(onChange: () -> Unit): () -> Unit {
        val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
        var previous = AppSessionStore.sessionGeneration.value
        accessChanged = onChange
        scope.launch { AppSessionStore.sessionGeneration.collect { next ->
            if (next != previous) { previous = next; onChange() }
        } }
        return { accessChanged = null; scope.cancel() }
    }
    private fun ownerLease(): AppSessionStore.SessionLease {
        checkAccount()
        if (AppSessionStore.currentUser.value?.isPlatformOwner != true) throw CancellationException("Owner access changed")
        return AppSessionStore.captureSession(uid) ?: throw CancellationException("Session changed")
    }
    private fun checkLease(lease: AppSessionStore.SessionLease) {
        checkAccount()
        if (!AppSessionStore.isCurrent(lease) || AppSessionStore.currentUser.value?.isPlatformOwner != true) {
            throw CancellationException("Owner access changed")
        }
    }
    private fun checkAccount() { if (FirebaseAuth.getInstance().currentUser?.uid != uid) throw CancellationException("Account changed") }
    private suspend fun call(function: String, fields: Map<String, Any>): Map<*, *> {
        val lease = ownerLease()
        val response = try {
            withChatServiceErrors { FirebaseFunctions.getInstance("us-central1").callWithAppCheckRetry(function, fields) }
        } catch (error: Exception) {
            checkLease(lease)
            val code = (error.cause as? FirebaseFunctionsException)?.code
            if (code == FirebaseFunctionsException.Code.PERMISSION_DENIED || code == FirebaseFunctionsException.Code.UNAUTHENTICATED) {
                accessChanged?.invoke()
            }
            throw error
        }
        checkLease(lease)
        return response.data as? Map<*, *> ?: error("Ungültige Betriebsantwort")
    }
    private fun report(row: Map<*, *>) = ChatReport(row["id"] as String, row["reason"] as String,
        row["status"] as String, (row["revision"] as Number).toLong(), (row["createdAt"] as Number).toLong(),
        row["decision"] as? String, row["note"] as? String, (row["excerpt"] as? List<*> ?: emptyList<Any>()).map {
            val item = it as Map<*, *>
            ChatReportExcerpt(item["text"] as String, (item["sentAt"] as Number).toLong(), item["speaker"] == "reported")
        })
    override suspend fun reports(cursor: String?): ChatPage<ChatReport> {
        val result = call("directChatModeration", mapOf("action" to "list") + (cursor?.let { mapOf("cursor" to it) } ?: emptyMap()))
        return ChatPage((result["items"] as List<*>).map { report(it as Map<*, *>) }, result["cursor"] as? String)
    }
    override suspend fun detail(id: String) = report(call("directChatModeration", mapOf("action" to "detail", "reportID" to id)))
    override suspend fun resolve(report: ChatReport, decision: String, note: String) {
        call("directChatModeration", mapOf("action" to "resolve", "reportID" to report.id,
            "revision" to report.revision, "decision" to decision, "note" to note))
    }
    override suspend fun operations(action: String, revision: Long?, policy: Map<String, Long>?, note: String?): ChatOperations {
        val values = mutableMapOf<String, Any>("action" to action)
        revision?.let { values["revision"] = it }; policy?.let { values["policy"] = it }; note?.let { values["note"] = it }
        val row = call("directChatOperations", values)
        val rawPolicy = row["policy"] as Map<*, *>
        val limits = listOf("dailyActions", "dailySendAttempts", "perUserDailyActions", "perUserDailySendAttempts")
            .mapNotNull { key -> (rawPolicy[key] as? Number)?.toLong()?.takeIf { it > 0 }?.let { key to it } }.toMap()
        return ChatOperations((row["revision"] as Number).toLong(), row["enabled"] == true,
            row["moderationReady"] == true, row["deletionReady"] == true, row["lockdown"] == true,
            row["day"] as String, (row["observedAt"] as Number).toLong(), (row["actions"] as? Number)?.toLong(),
            (row["sendAttempts"] as? Number)?.toLong(), limits)
    }
}
