package com.nash.skyos.data

import com.google.firebase.functions.FirebaseFunctions
import java.util.UUID
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.tasks.await
import com.nash.skyos.util.AppLanguage

/** Opt-in complete-response adapter. Never used as an automatic direct-provider fallback. */
class ServerBackedAiTextClient(
    private val transport: suspend (Map<String, Any>) -> Map<*, *>,
) : AiTextService {
    override val delivery = AiTextDelivery.CompleteResponse
    constructor(functions: FirebaseFunctions) : this({ payload ->
        functions.getHttpsCallable("generateAiText").call(payload).await().data as? Map<*, *>
            ?: throw IllegalStateException("Invalid AI server response")
    })

    override suspend fun generateText(
        prompt: String,
        mode: String,
        aiLevel: String,
        onPartial: (String) -> Unit,
    ): AiGeneratedTextResult {
        val normalizedPrompt = prompt.trim()
        require(normalizedPrompt.isNotEmpty() && normalizedPrompt.length <= AiTextContextBuilder.MaximumRequestCharacters)
        require(mode in setOf("general", "faq", "caption", "release_plan", "briefing", "merch_copy", "video_concept"))
        require(aiLevel in setOf("standard", "advanced", "pro"))
        currentCoroutineContext().ensureActive()
        // No retries: a request ID does not prove backend charging idempotency.
        val payload = transport(mapOf("prompt" to normalizedPrompt, "mode" to mode,
            "aiLevel" to aiLevel, "requestId" to UUID.randomUUID().toString(), "appLanguage" to AppLanguage.code))
        currentCoroutineContext().ensureActive()
        val result = parseResponse(payload)
        currentCoroutineContext().ensureActive()
        onPartial(result.text) // One final callback, not simulated streaming.
        return result
    }

    companion object {
        internal fun parseResponse(payload: Map<*, *>): AiGeneratedTextResult {
            val reply = (payload["reply"] as? String)?.trim()?.takeIf { it.isNotEmpty() }
                ?: throw IllegalStateException("Invalid AI server response")
            val retention = wholeNonNegative(payload["historyRetentionDays"])
            require(retention <= 3650) { "Invalid AI history retention" }
            val usage = payload["usage"] as? Map<*, *>
                ?: throw IllegalStateException("Missing AI server quota")
            val remaining = wholeNonNegative(usage["remainingForKind"])
            val limit = wholeNonNegative(usage["limitForKind"])
            require(remaining <= limit) { "Invalid AI server quota" }
            return AiGeneratedTextResult(reply, retention, parseAiUsageSnapshot(usage),
                parseAiBotDecision(payload["botDecision"]))
        }

        private fun wholeNonNegative(value: Any?): Int {
            val number = (value as? Number)?.toDouble()
                ?: throw IllegalStateException("Missing numeric AI metadata")
            require(number.isFinite() && number >= 0 && number <= Int.MAX_VALUE &&
                number == number.toInt().toDouble()) { "Invalid numeric AI metadata" }
            return number.toInt()
        }
    }
}
