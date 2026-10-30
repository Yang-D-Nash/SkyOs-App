package com.nash.skyos.data.repository

import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.functions.FirebaseFunctions
import com.google.firebase.functions.FirebaseFunctionsException
import com.nash.skyos.data.callWithAppCheckRetry
import com.nash.skyos.model.chat.AppNotificationItem
import com.nash.skyos.model.chat.AppNotificationPage
import com.nash.skyos.model.chat.AppNotificationRepository
import com.nash.skyos.model.chat.AppNotificationTarget
import com.nash.skyos.model.chat.ChatProfile
import com.nash.skyos.model.chat.ChatSummary
import com.nash.skyos.model.chat.SupportTicket
import kotlinx.coroutines.CancellationException

class FirebaseAppNotificationRepository(private val uid: String) : AppNotificationRepository {
    private fun requireAccountContext() {
        if (FirebaseAuth.getInstance().currentUser?.uid != uid) throw CancellationException()
    }
    private suspend fun call(action: String, values: Map<String, Any> = emptyMap()): Map<*, *> {
        requireAccountContext()
        try {
            val result = FirebaseFunctions.getInstance("us-central1").callWithAppCheckRetry("notificationsV1", values + mapOf("action" to action, "uid" to uid))
            requireAccountContext()
            return result.data as? Map<*, *> ?: error("Ungültige Antwort.")
        } catch (cancel: CancellationException) { throw cancel }
        catch (error: Exception) {
            requireAccountContext()
            val message = when ((error as? FirebaseFunctionsException)?.code) {
                FirebaseFunctionsException.Code.ABORTED -> "Einstellungen wurden inzwischen geändert. Bitte neu laden."
                FirebaseFunctionsException.Code.RESOURCE_EXHAUSTED -> "Das Nutzungs- oder Gerätelimit ist erreicht. Bitte später erneut versuchen."
                FirebaseFunctionsException.Code.NOT_FOUND -> if (action == "resolve") "Dieses Ziel ist nicht mehr verfügbar oder gehört nicht zu deinem Konto." else "Der Benachrichtigungsdienst muss erst serverseitig bereitgestellt werden."
                FirebaseFunctionsException.Code.UNIMPLEMENTED -> "Der Benachrichtigungsdienst muss erst serverseitig bereitgestellt werden."
                FirebaseFunctionsException.Code.PERMISSION_DENIED, FirebaseFunctionsException.Code.UNAUTHENTICATED -> "Diese Benachrichtigung ist für dein Konto nicht verfügbar. Bitte erneut anmelden."
                else -> "Benachrichtigungen sind momentan nicht erreichbar. Bitte später erneut versuchen."
            }
            throw IllegalStateException(message, error)
        }
    }
    override suspend fun load(before: String?): AppNotificationPage {
        val result = call("load", before?.let { mapOf("before" to it) } ?: emptyMap())
        val items = (result["items"] as? List<*>)?.mapNotNull { raw ->
            val row = raw as? Map<*, *> ?: return@mapNotNull null
            AppNotificationItem(row["id"] as? String ?: return@mapNotNull null, row["title"] as? String ?: "Benachrichtigung",
                row["body"] as? String ?: "", row["category"] as? String ?: "", row["reference"] as? String ?: "",
                (row["createdAt"] as? Number)?.toLong() ?: 0, row["read"] == true)
        }.orEmpty()
        val prefs = result["preferences"] as? Map<*, *>
        return AppNotificationPage(items, listOf("chats", "orders", "support").associateWith { prefs?.get(it) == true },
            (result["revision"] as? Number)?.toInt() ?: 0, result["enabled"] == true, result["before"] as? String)
    }
    override suspend fun save(preferences: Map<String, Boolean>, revision: Int): Int =
        (call("save", mapOf("preferences" to preferences, "revision" to revision))["revision"] as? Number)?.toInt() ?: error("Ungültige Antwort.")
    override suspend fun resolve(id: String): AppNotificationTarget {
        val target = call("resolve", mapOf("eventId" to id))["target"] as? Map<*, *> ?: error("Ziel nicht verfügbar.")
        val type = target["type"] as? String ?: error("Ziel nicht verfügbar.")
        check(type in listOf("chat", "order", "support"))
        val ref = target["reference"] as? String ?: error("Ziel nicht verfügbar.")
        val chat = (target["chat"] as? Map<*, *>)?.let { value ->
            val peer = value["peer"] as? Map<*, *> ?: error("Kontakt nicht verfügbar.")
            ChatSummary(ref, ChatProfile(peer["handle"] as? String ?: "", peer["name"] as? String ?: ""),
                value["status"] as? String ?: "unknown", value["incoming"] == true, (value["updatedAt"] as? Number)?.toLong() ?: 0)
        }
        val support = (target["support"] as? Map<*, *>)?.let { value ->
            SupportTicket(ref, value["title"] as? String ?: "Anliegen", value["body"] as? String ?: "",
                value["status"] as? String ?: "unknown", (value["revision"] as? Number)?.toLong() ?: 0,
                (value["createdAt"] as? Number)?.toLong() ?: 0, value["liveRequested"] == true)
        }
        return AppNotificationTarget(type, ref, chat, support)
    }
    override suspend fun markRead(id: String) { call("read", mapOf("eventId" to id)) }
}
