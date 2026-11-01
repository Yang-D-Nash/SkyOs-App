package com.nash.skyos.data.repository

import com.google.firebase.Timestamp
import com.google.firebase.firestore.FieldValue
import com.google.firebase.firestore.FirebaseFirestore
import com.nash.skyos.productivity.HomeCaptureRequest
import com.nash.skyos.productivity.ReminderCreationSession
import kotlinx.coroutines.tasks.await
import java.util.Date

class FirebaseHomeCaptureWriter(
    private val database: FirebaseFirestore,
    private val session: () -> ReminderCreationSession?,
) {
    suspend fun create(request: HomeCaptureRequest) {
        require(request.collection == "tasks" || request.collection == "notes")
        check(session() == request.session)
        val ref = database.collection("users").document(request.session.uid)
            .collection(request.collection).document(request.id)
        database.runTransaction { transaction ->
            check(session() == request.session)
            val existing = transaction.get(ref)
            check(session() == request.session)
            val payload = buildMap<String, Any> {
                put("title", request.title)
                put("source", "manual")
                if (request.collection == "tasks") {
                    put("description", request.content)
                    put("status", "open")
                    put("priority", "normal")
                    request.dueMillis?.let { put("dueAt", Timestamp(Date(it))) }
                } else {
                    put("content", request.content)
                    put("expiresAt", Timestamp(Date(request.expiresMillis)))
                }
            }
            if (existing.exists()) {
                check(payload.all { (key, value) -> existing.get(key) == value })
                if (request.collection == "tasks") check(existing.getTimestamp("dueAt")?.toDate()?.time == request.dueMillis)
            } else transaction.set(ref, payload + mapOf(
                "createdAt" to FieldValue.serverTimestamp(), "updatedAt" to FieldValue.serverTimestamp(),
            ))
        }.await()
    }
}
