package com.nash.skyos.model.ai

import java.util.UUID

data class AiConversationTitleTarget(val userId: String, val source: String, val sessionId: String,
    val accountEpoch: Long, val conversationRevision: Int)

data class AiConversationTitleRequest(val target: AiConversationTitleTarget, val expectedTitle: String, val newTitle: String)

data class AiConversationTitleReceipt(val target: AiConversationTitleTarget, val documentId: String,
    val title: String, val updatedAtEpochMillis: Long)

enum class AiConversationTitleFailure {
    Offline, Invalid, Missing, WrongSource, Conflict, Unavailable, VerificationUnavailable, AccountChanged,
}

class AiConversationTitleException(val reason: AiConversationTitleFailure, val cloudTitle: String? = null,
    val commitAcknowledged: Boolean = false) : Exception(reason.name)

fun interface AiConversationTitleWriting {
    suspend fun rename(request: AiConversationTitleRequest): AiConversationTitleReceipt
}

enum class AiConversationTitlePhase { Idle, Pending, Confirmed, Failed, Conflict }

data class AiConversationTitleState(val phase: AiConversationTitlePhase = AiConversationTitlePhase.Idle,
    val target: AiConversationTitleTarget? = null, val attempt: Long = 0,
    val receipt: AiConversationTitleReceipt? = null, val failure: AiConversationTitleFailure? = null,
    val cloudTitle: String? = null, val commitAcknowledged: Boolean = false)

object AiConversationTitleValidation {
    fun valid(request: AiConversationTitleRequest): Boolean = request.target.userId.isNotBlank() &&
        !request.target.userId.contains('/') && request.target.source in setOf("bot", "agent") &&
        candidates(request.target.sessionId).isNotEmpty() && request.newTitle.isNotBlank() && request.newTitle.length in 1..120

    /** Only canonical UUID case variants. Never scan, infer or create a missing rename target. */
    fun candidates(id: String): List<String> {
        val lower = runCatching { UUID.fromString(id).toString() }.getOrNull() ?: return emptyList()
        if (!lower.equals(id, ignoreCase = true)) return emptyList()
        return listOf(lower, lower.uppercase(java.util.Locale.ROOT)).distinct().sorted()
    }

    fun sameSession(first: String, second: String): Boolean =
        candidates(first).firstOrNull()?.let { it == candidates(second).firstOrNull() } ?: (first == second)
}
