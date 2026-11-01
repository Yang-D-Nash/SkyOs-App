package com.nash.skyos.productivity

/** A frozen attempt; IDs and expiry survive an explicit retry while this ViewModel lives. */
data class HomeCaptureRequest(
    val session: ReminderCreationSession,
    val collection: String,
    val title: String,
    val content: String,
    val dueMillis: Long?,
    val id: String = java.util.UUID.randomUUID().toString(),
    val expiresMillis: Long = System.currentTimeMillis() + 7L * 24 * 60 * 60 * 1000,
)

data class HomeCaptureState(val saving: Boolean = false, val failed: Boolean = false, val collection: String? = null)
