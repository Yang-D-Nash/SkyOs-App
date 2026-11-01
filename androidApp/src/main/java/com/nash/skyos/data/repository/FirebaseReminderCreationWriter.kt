package com.nash.skyos.data.repository

import com.google.firebase.Timestamp
import com.google.firebase.firestore.FieldValue
import com.google.firebase.firestore.FirebaseFirestore
import com.nash.skyos.productivity.ReminderCreationSession
import com.nash.skyos.productivity.ReminderSubmission
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.tasks.await
import java.util.Date

/** Reads the stable request document before creating it; an acknowledged retry does not rewrite it. */
class FirebaseReminderCreationWriter(private val database: FirebaseFirestore,
    private val currentSession: () -> ReminderCreationSession?) {
    suspend fun create(request: ReminderSubmission) {
        fun checkSession() { if (currentSession() != request.session) throw CancellationException("Account changed") }
        checkSession()
        val ref = database.collection("users").document(request.session.uid).collection("reminders").document(request.id)
        database.runTransaction { transaction ->
            checkSession()
            val existing = transaction.get(ref)
            checkSession()
            if (existing.exists()) {
                check(existing.getString("title") == request.title &&
                    existing.getString("status") == "scheduled" &&
                    existing.getTimestamp("scheduledAt")?.toDate()?.time == request.dueMillis &&
                    existing.getString("timezone") == request.timezone) { "Reminder reference conflict" }
            } else transaction.set(ref, mapOf("title" to request.title, "scheduledAt" to Timestamp(Date(request.dueMillis)),
                "timezone" to request.timezone, "status" to "scheduled", "source" to "manual",
                "createdAt" to FieldValue.serverTimestamp(), "updatedAt" to FieldValue.serverTimestamp()))
            Unit
        }.await()
    }
}
