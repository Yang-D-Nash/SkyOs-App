package com.nash.skyos.data

import com.google.firebase.Firebase
import com.google.firebase.ai.GenerativeModel
import com.google.firebase.ai.ai
import com.google.firebase.ai.type.GenerativeBackend
import com.google.firebase.ai.type.generationConfig
import com.nash.skyos.R
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.flow.collect
import android.os.SystemClock

data class AiGeneratedTextResult(
    val text: String,
    val historyRetentionDays: Int,
    val usage: AiUsageSnapshot? = null,
    val decision: AiBotDecision? = null,
)

class AiChatClient(
    private val textModel: GenerativeModel = Firebase
        .ai(backend = GenerativeBackend.googleAI())
        .generativeModel(
            modelName = FREE_TEXT_MODEL_NAME,
            generationConfig = generationConfig {
                temperature = 0.65f
                maxOutputTokens = 1_024
            },
        ),
) : AiTextService {
    override val delivery = AiTextDelivery.Streaming

    override suspend fun generateText(prompt: String, mode: String, aiLevel: String,
                             onPartial: (String) -> Unit): AiGeneratedTextResult {
        require(prompt.length <= MAXIMUM_PROMPT_CHARACTERS) {
            AppTextResolver.string(R.string.ai_prompt_too_long)
        }
        if (!AppNetworkMonitor.isOnline.value) {
            error(AppTextResolver.string(R.string.ai_chat_error_offline))
        }

        val reply = try {
            val accumulated = StringBuilder()
            var lastPublishedAt = 0L
            textModel.generateContentStream(directTextPrompt(prompt, mode, aiLevel)).collect { response ->
                currentCoroutineContext().ensureActive()
                val delta = response.text.orEmpty()
                if (delta.isNotEmpty()) {
                    accumulated.append(delta)
                    val now = SystemClock.elapsedRealtime()
                    if (now - lastPublishedAt >= 60L) {
                        onPartial(accumulated.toString())
                        lastPublishedAt = now
                    }
                }
            }
            currentCoroutineContext().ensureActive()
            accumulated.toString().takeIf { it.isNotBlank() }
                ?: error(AppTextResolver.string(R.string.ai_chat_error_response_missing))
        } catch (error: CancellationException) {
            throw error
        } catch (error: Throwable) {
            throw IllegalStateException(
                AppTextResolver.string(R.string.ai_chat_error_text_service_unavailable),
                error,
            )
        }

        return AiGeneratedTextResult(
            text = reply,
            historyRetentionDays = 3,
            usage = null,
            decision = AiBotDecision(
                state = "complete",
                route = "assistant",
                topic = "",
                summary = "Antwort ueber Firebase AI Logic.",
                promptVersion = "spark-direct-v1",
                qualityMode = mode,
                faqMode = "",
                ownerMode = "",
                answerLength = "standard",
                personalityStyle = "clear_creator_assistant",
                loggingLevel = "minimal",
                diagnosticsMode = "",
                ownerDiagnosticActive = false,
                selectedModel = FREE_TEXT_MODEL_NAME,
                selectedProvider = "firebase_ai_logic_google_ai",
                fallbackActivated = false,
                fallbackReason = "",
                responseLimited = false,
                responseLimitReason = "",
                blocked = false,
                blockReason = "",
                retryable = false,
                retryReason = "",
                trace = listOf("spark_direct_text"),
            ),
        )
    }

    private fun directTextPrompt(prompt: String, mode: String, aiLevel: String): String {
        val boundedPrompt = prompt
        return """
            Du bist der 22kydwn Bot, ein klarer und hilfreicher Assistent fuer Creator, Musik, Content, Planung und Alltag.
            Antworte in der Sprache der Nutzeranfrage. Bleibe konkret, ehrlich und kompakt. Erfinde keine angeblichen App-Aktionen, Uploads, Bestellungen oder externen Ergebnisse. Weise bei rechtlichen, medizinischen oder finanziellen Themen knapp darauf hin, dass deine Antwort keine Fachberatung ersetzt.

            Gewaehlter Textmodus: $mode
            Gewaehltes KI-Level: $aiLevel

            Anfrage und freigegebener Chat-Kontext:
            $boundedPrompt
        """.trimIndent()
    }

    private companion object {
        const val FREE_TEXT_MODEL_NAME = "gemini-3.5-flash-lite"
        const val MAXIMUM_PROMPT_CHARACTERS = 12_000
    }
}
