package com.nash.skyos.data.repository

import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.firestore.FirebaseFirestore
import com.google.firebase.firestore.FieldPath
import com.google.firebase.firestore.Query
import com.google.firebase.firestore.MetadataChanges
import com.google.firebase.functions.FirebaseFunctions
import com.nash.skyos.data.callWithAppCheckRetry
import com.nash.skyos.model.chat.ChatMessage
import com.nash.skyos.model.chat.ChatPage
import com.nash.skyos.model.chat.ChatProfile
import com.nash.skyos.model.chat.ChatSummary
import com.nash.skyos.model.chat.DirectChatRepository
import com.nash.skyos.model.chat.DirectChatAccountEpoch
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.channels.awaitClose
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.callbackFlow

/** Account-bound transport. No direct writes, directory scans or persistent outbox. */
class FirebaseDirectChatRepository(
    private val uid: String,
    private val profileCache: com.nash.skyos.data.DirectChatProfileCache? = null,
) : DirectChatRepository {
    override fun cachedProfile(): ChatProfile? = profileCache?.load()
    override fun rememberProfile(profile: ChatProfile?) { profileCache?.save(profile) }
    private val auth = FirebaseAuth.getInstance()
    private val database = FirebaseFirestore.getInstance()
    private val functions = FirebaseFunctions.getInstance("us-central1")
    override fun observeAccountChanges(onChange: () -> Unit): () -> Unit {
        var previous = auth.currentUser?.uid
        val observer = FirebaseAuth.AuthStateListener {
            val next = it.currentUser?.uid
            if (next != previous) { previous = next; onChange() }
        }
        auth.addAuthStateListener(observer)
        return { auth.removeAuthStateListener(observer) }
    }
    private fun checkAccount() { if (auth.currentUser?.uid != uid) throw CancellationException("Account changed") }
    private fun checkEpoch(epoch: DirectChatAccountEpoch, captured: Long) {
        checkAccount()
        if (!epoch.accepts(uid, captured)) throw CancellationException("Account session changed")
    }
    private suspend fun call(action: String, values: Map<String, Any> = emptyMap()): Map<*, *> {
        checkAccount()
        val epoch = DirectChatAccountEpoch(auth.currentUser?.uid)
        val captured = requireNotNull(epoch.capture(uid))
        val observer = FirebaseAuth.AuthStateListener { epoch.observe(it.currentUser?.uid) }
        auth.addAuthStateListener(observer)
        try {
            val result = withChatServiceErrors { functions.callWithAppCheckRetry("directChat", values + ("action" to action)) }
            checkEpoch(epoch, captured)
            return result.data as? Map<*, *> ?: error("Ungültige Chatantwort")
        } catch (error: Exception) {
            checkEpoch(epoch, captured)
            throw error
        } finally { auth.removeAuthStateListener(observer) }
    }
    private fun profile(row: Map<*, *>) = ChatProfile(row["handle"] as String, row["name"] as String, row["disabled"] == true)
    private fun summary(id: String, row: Map<*, *>) = ChatSummary(id, profile(row["peer"] as Map<*, *>),
        row["status"] as String, row["incoming"] == true, (row["updatedAt"] as Number).toLong())
    private fun message(id: String, row: Map<*, *>, live: Boolean) = ChatMessage(id, row["text"] as String,
        if (live) row["sender"] == uid else row["own"] == true, (row["sentAt"] as Number).toLong())
    override suspend fun profile() = (call("profile")["profile"] as? Map<*, *>)?.let(::profile)
    override suspend fun setup(handle: String, name: String) { call("setup", mapOf("handle" to handle, "name" to name)) }
    override suspend fun request(handle: String) { call("request", mapOf("handle" to handle)) }
    override suspend fun send(id: String, text: String, messageId: String): String {
        call("send", mapOf("chatID" to id, "text" to text, "messageID" to messageId))
        return "${uid}_$messageId"
    }
    override suspend fun act(action: String, id: String, reason: String?) {
        call(action, mapOf("chatID" to id) + (reason?.let { mapOf("reason" to it) } ?: emptyMap()))
    }
    override suspend fun inbox(cursor: String?): ChatPage<ChatSummary> {
        val data = call("inbox", cursor?.let { mapOf("cursor" to it) } ?: emptyMap())
        val rows = data["items"] as? List<*> ?: error("Ungültige Chatliste")
        return ChatPage(rows.map { val row = it as Map<*, *>; summary(row["id"] as String, row) }, data["cursor"] as? String)
    }
    override suspend fun messages(id: String, cursor: String?): ChatPage<ChatMessage> {
        val data = call("messages", mapOf("chatID" to id) + (cursor?.let { mapOf("cursor" to it.toLong()) } ?: emptyMap()))
        val rows = data["items"] as? List<*> ?: error("Ungültige Nachrichten")
        return ChatPage(rows.map { val row = it as Map<*, *>; message(row["id"] as String, row, false) }.reversed(),
            (data["cursor"] as? Number)?.toLong()?.toString())
    }
    override fun liveInbox(): Flow<Result<ChatPage<ChatSummary>>> = observe(
        database.collection("directChatInboxes").document(uid).collection("items")
            .orderBy("updatedAt", Query.Direction.DESCENDING).orderBy(FieldPath.documentId(), Query.Direction.DESCENDING).limit(30),
    ) { rows ->
        val items = rows.map { summary(it.id, requireNotNull(it.data)) }
        ChatPage(items, items.lastOrNull()?.takeIf { items.size == 30 }?.let { "${it.updatedAt}_${it.id}" })
    }
    override fun liveMessages(id: String): Flow<Result<ChatPage<ChatMessage>>> = observe(
        database.collection("directChats").document(id).collection("messages")
            .orderBy("sequence", Query.Direction.DESCENDING).limit(40),
    ) { rows -> ChatPage(rows.map { message(it.id, requireNotNull(it.data), true) }.reversed(),
        rows.lastOrNull()?.takeIf { rows.size == 40 }?.getLong("sequence")?.toString()) }

    private fun <T> observe(query: Query, decode: (List<com.google.firebase.firestore.DocumentSnapshot>) -> ChatPage<T>): Flow<Result<ChatPage<T>>> = callbackFlow {
        checkAccount()
        val authListener = FirebaseAuth.AuthStateListener {
            if (it.currentUser?.uid != uid) close(CancellationException("Account changed"))
        }
        auth.addAuthStateListener(authListener)
        val listener = query.addSnapshotListener(MetadataChanges.INCLUDE) { snapshot, error ->
            if (auth.currentUser?.uid != uid) { close(CancellationException("Account changed")); return@addSnapshotListener }
            if (error != null) trySend(Result.failure(error))
            // A non-empty cache shows instantly (flagged); an empty cache is not an empty inbox and waits for the server.
            else if (snapshot != null && !(snapshot.metadata.isFromCache && snapshot.isEmpty)) trySend(runCatching {
                decode(snapshot.documents).copy(cached = snapshot.metadata.isFromCache)
            })
        }
        awaitClose { listener.remove(); auth.removeAuthStateListener(authListener) }
    }
}
