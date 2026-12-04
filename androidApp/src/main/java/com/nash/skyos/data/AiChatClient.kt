package com.nash.skyos.data

import com.google.firebase.functions.FirebaseFunctions
import com.nash.skyos.R

data class AiGeneratedTextResult(
    val text: String,
    val historyRetentionDays: Int,
    val usage: AiUsageSnapshot? = null,
    val decision: AiBotDecision? = null,
)


// All default text requests pass through server entitlement, quota and owner-budget authorization.
// No direct-provider fallback: unavailable/denied server requests must remain denied.
class AiChatClient(
    private val service: AiTextService = ServerStreamingAiTextClient(
        FirebaseFunctions.getInstance("us-central1"),
    ),
) : AiTextService {
    override val delivery get() = service.delivery

    override suspend fun generateText(
        prompt: String, mode: String, aiLevel: String,
        onPartial: (String) -> Unit,
    ): AiGeneratedTextResult {
        if (!AppNetworkMonitor.isOnline.value) {
            error(AppTextResolver.string(R.string.ai_chat_error_offline))
        }
        return service.generateText(prompt, mode, aiLevel, onPartial)
    }

    override suspend fun generateText(
        prompt: String, mode: String, aiLevel: String, workspace: AiWorkspaceSelection?,
        onPartial: (String) -> Unit,
    ): AiGeneratedTextResult {
        if (!AppNetworkMonitor.isOnline.value) {
            error(AppTextResolver.string(R.string.ai_chat_error_offline))
        }
        return service.generateText(prompt, mode, aiLevel, workspace, onPartial)
    }
}
