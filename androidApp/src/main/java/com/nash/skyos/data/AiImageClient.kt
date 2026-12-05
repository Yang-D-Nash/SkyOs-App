package com.nash.skyos.data

import android.util.Base64
import com.google.firebase.functions.FirebaseFunctions
import com.google.firebase.functions.FirebaseFunctionsException
import com.nash.skyos.R
import com.nash.skyos.util.rethrowCancellation
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.tasks.await
import kotlinx.coroutines.CancellationException
import java.util.concurrent.TimeUnit

data class AiGeneratedVisualResult(
    val text: String,
    val imageBytes: ByteArray,
    val mimeType: String,
    val historyRetentionDays: Int,
    val usage: AiUsageSnapshot? = null,
    val decision: AiBotDecision? = null,
)

open class AiImageClient(
    private val functions: FirebaseFunctions = FirebaseFunctions.getInstance("us-central1"),
) {
    open suspend fun generateVisual(prompt: String, aiLevel: String): AiGeneratedVisualResult =
        generateVisual(prompt, aiLevel, personaId = null)

    /** Mit freigegebener Person: nur die Szene geht mit, der Server holt die Referenz selbst. */
    open suspend fun generateVisual(prompt: String, aiLevel: String, personaId: String?): AiGeneratedVisualResult {
        currentCoroutineContext().ensureActive()
        val result = generateVisualOnce(prompt, aiLevel, personaId)
        currentCoroutineContext().ensureActive()
        return result
    }

    private suspend fun generateVisualOnce(prompt: String, aiLevel: String, personaId: String?): AiGeneratedVisualResult {
        if (!AppNetworkMonitor.isOnline.value) {
            error(AppTextResolver.string(R.string.ai_visual_error_offline))
        }

        val result = try {
            val callable = functions.getHttpsCallable("generateAiVisual")
            // Bildbearbeitung mit Referenz dauert länger als reines Text-zu-Bild.
            if (personaId != null) callable.setTimeout(130, TimeUnit.SECONDS)
            callable.call(buildMap {
                put("prompt", prompt)
                put("aiLevel", aiLevel)
                personaId?.let { put("personaId", it) }
            }).await()
        } catch (error: Throwable) {
            if (error is CancellationException) rethrowCancellation(error)
            AiPersonaException.from(error)?.let { throw it }
            if (error.serverAiIsUnavailable()) {
                throw IllegalStateException(
                    AppTextResolver.string(R.string.ai_visual_error_server_plan_required),
                    error,
                )
            }
            throw error
        }

        // A completed HTTP request may race with Stop; do not decode/publish its image afterward.
        currentCoroutineContext().ensureActive()
        val data = result.data as? Map<*, *> ?: error(AppTextResolver.string(R.string.ai_visual_error_response_unreadable))
        val imagePayload = data["imageBase64"] as? String
        val imageBytes = imagePayload
            ?.takeIf { it.isNotBlank() }
            ?.let(::decodeImagePayload)
            ?: error(AppTextResolver.string(R.string.ai_visual_error_no_image_data))

        currentCoroutineContext().ensureActive()
        return AiGeneratedVisualResult(
            text = (data["text"] as? String)?.takeIf { it.isNotBlank() }
                ?: AppTextResolver.string(R.string.ai_visual_generated_fallback_text),
            imageBytes = imageBytes,
            mimeType = (data["mimeType"] as? String)?.takeIf { it.isNotBlank() } ?: "image/png",
            historyRetentionDays = (data["historyRetentionDays"] as? Number)?.toInt() ?: 3,
            usage = parseAiUsageSnapshot(data["usage"]),
            decision = parseAiBotDecision(data["botDecision"]),
        )
    }
}

private fun decodeImagePayload(payload: String): ByteArray {
    val normalized = payload
        .trim()
        .substringAfter(",", payload.trim())
        .filterNot(Char::isWhitespace)

    val decodeFlags = listOf(
        Base64.DEFAULT,
        Base64.NO_WRAP,
        Base64.URL_SAFE or Base64.NO_WRAP,
        Base64.URL_SAFE,
    )

    decodeFlags.forEach { flags ->
        runCatching {
            Base64.decode(normalized, flags)
        }.getOrNull()?.takeIf { it.isNotEmpty() }?.let { return it }
    }

    error(AppTextResolver.string(R.string.ai_visual_error_no_image_data))
}

private fun Throwable.serverAiIsUnavailable(): Boolean =
    this is FirebaseFunctionsException && when (code) {
        FirebaseFunctionsException.Code.NOT_FOUND,
        FirebaseFunctionsException.Code.UNIMPLEMENTED,
        FirebaseFunctionsException.Code.FAILED_PRECONDITION,
        -> true

        else -> false
    }
