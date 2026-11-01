package com.nash.skyos.data.repository

import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.functions.FirebaseFunctions
import com.nash.skyos.data.callWithAppCheckRetry
import com.nash.skyos.model.chat.ChatMessage
import com.nash.skyos.model.chat.SupportChatRepository
import com.nash.skyos.model.chat.SupportMessages
import com.nash.skyos.model.chat.SupportTicket
import kotlinx.coroutines.CancellationException

class FirebaseSupportChatRepository(private val uid: String) : SupportChatRepository {
    override fun observeAccountChanges(onChange: () -> Unit): () -> Unit {
        val auth = FirebaseAuth.getInstance()
        var previous = auth.currentUser?.uid
        val observer = FirebaseAuth.AuthStateListener {
            val next = it.currentUser?.uid
            if (next != previous) { previous = next; onChange() }
        }
        auth.addAuthStateListener(observer)
        return { auth.removeAuthStateListener(observer) }
    }
    private val functions = FirebaseFunctions.getInstance("us-central1")
    private fun checkAccount() { if (FirebaseAuth.getInstance().currentUser?.uid != uid) throw CancellationException("Account changed") }
    private suspend fun call(action: String, fields: Map<String, Any> = emptyMap()): Map<*, *> {
        checkAccount()
        val data = withChatServiceErrors { functions.callWithAppCheckRetry("supportRequests", fields + ("action" to action)) }.data
        checkAccount()
        return data as? Map<*, *> ?: error("Ungültige Supportantwort")
    }
    override suspend fun list(mode: String): List<SupportTicket> {
        require(mode in listOf("listMine", "assigned", "queue"))
        return (call(mode)["items"] as List<*>).map { value ->
            val row = value as Map<*, *>
            SupportTicket(row["id"] as String, row["title"] as String, row["body"] as String,
                row["status"] as String, (row["revision"] as Number).toLong(),
                (row["createdAt"] as Number).toLong(), row["liveRequested"] == true)
        }
    }
    override suspend fun create(id: String, title: String, body: String, live: Boolean) {
        call("create", mapOf("id" to id, "title" to title, "body" to body, "liveRequested" to live))
    }
    override suspend fun change(action: String, item: SupportTicket, target: String?) {
        call(action, mapOf("id" to item.id, "revision" to item.revision) + (target?.let { mapOf("targetUid" to it) } ?: emptyMap()))
    }
    override suspend fun messages(id: String, cursor: Long?): SupportMessages {
        val data = call("messages", mapOf("id" to id) + (cursor?.let { mapOf("cursor" to it) } ?: emptyMap()))
        val messages = (data["items"] as List<*>).map { value ->
            val row = value as Map<*, *>
            ChatMessage(row["id"] as String, row["text"] as String, row["own"] == true, (row["sentAt"] as Number).toLong())
        }.reversed()
        return SupportMessages(messages, (data["cursor"] as? Number)?.toLong(), data["status"] as String, data["canSend"] == true)
    }
    override suspend fun send(id: String, messageId: String, text: String) {
        call("send", mapOf("id" to id, "messageID" to messageId, "text" to text))
    }
}
