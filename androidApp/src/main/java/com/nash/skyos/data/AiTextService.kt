package com.nash.skyos.data

enum class AiTextDelivery {
    Streaming, CompleteResponse;

    fun isStreamingUpdate(text: String): Boolean = this == Streaming && text.isNotBlank()
}

/** Callback contains accumulated text. CompleteResponse publishes only the final answer. */
interface AiTextService {
    val delivery: AiTextDelivery

    suspend fun generateText(
        prompt: String,
        mode: String,
        aiLevel: String,
        onPartial: (String) -> Unit = {},
    ): AiGeneratedTextResult

    /** Mit Projekt/Assistent aus der Seitenleiste; der Server liest deren Anweisungen selbst. */
    suspend fun generateText(
        prompt: String,
        mode: String,
        aiLevel: String,
        workspace: AiWorkspaceSelection?,
        onPartial: (String) -> Unit,
    ): AiGeneratedTextResult = generateText(prompt, mode, aiLevel, onPartial)
}
