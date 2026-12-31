package com.nash.skyos.data

import de.skydown.godai.sdk.routing.GodaiClarifier.Language
import de.skydown.godai.sdk.routing.GodaiEmbeddingV21
import de.skydown.godai.sdk.routing.GodaiEmbeddingV21.Result
import de.skydown.godai.sdk.routing.GodaiLocalEmbedding
import de.skydown.godai.sdk.routing.GodaiRouter.Decision
import de.skydown.godai.sdk.routing.GodaiTopics.Step
import java.util.Locale
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.ensureActive

/** Short-lived replay of confirmed turns. V21 never receives model answer text. */
internal object GodaiV21Context {
    suspend fun select(
        question: String,
        previous: List<Pair<String, String>>,
        filtered: List<Pair<String, String>>,
    ): List<Pair<String, String>> {
        val recent = previous.takeLast(5)
        if (recent.isEmpty() || question.toByteArray().size > 384 || !question.endsWith('?') ||
            question.startsWith('#') || ':' in question || filtered.takeLast(recent.size) != recent) return filtered
        return try {
            replay(question, recent, filtered)
        } catch (_: LinkageError) {
            // A missing native RC.1 bridge must not disable ordinary on-device chat.
            filtered
        }
    }

    private suspend fun replay(
        question: String,
        recent: List<Pair<String, String>>,
        filtered: List<Pair<String, String>>,
    ): List<Pair<String, String>> {
        val language = if (Locale.getDefault().language == "de") Language.DE else Language.EN
        for (start in recent.indices) {
            currentCoroutineContext().ensureActive()
            val seed = recent[start].first
            if (seed.toByteArray().size > 384 || ':' in seed || seed.startsWith('#') ||
                GodaiLocalEmbedding.encode(seed) == null) continue
            val router = GodaiEmbeddingV21()
            try {
                val opened = router.begin("New topic: Session", language) as? Result.Routed
                if (opened?.step !is Step.Switched || !router.setEmbeddedProfile("Session", seed)) continue
                var accepted = true
                for (index in start until recent.size) {
                    currentCoroutineContext().ensureActive()
                    val text = recent[index].first
                    val item = if (text.toByteArray().size <= 384 && !text.startsWith('#') && ':' !in text)
                        (router.begin(text, language) as? Result.Ready)?.item else null
                    if (item == null || item.work.turn.decision !is Decision.Standard || item.depth != index - start ||
                        (index != start && item.reference?.text != "turn-${index - 1}") ||
                        !router.finish(item, "turn-$index")) {
                        accepted = false
                        break
                    }
                }
                if (!accepted) continue
                currentCoroutineContext().ensureActive()
                when (val next = router.begin(question, language)) {
                    is Result.Ready -> {
                        val item = next.item
                        if (item.work.turn.decision !is Decision.Standard || item.depth != recent.size - start ||
                            item.reference?.text != "turn-${recent.lastIndex}") return filtered
                        return filtered.takeLast(item.depth)
                    }
                    is Result.NeedsContext -> return when (next.reason) {
                        GodaiEmbeddingV21.Reason.LIMIT, GodaiEmbeddingV21.Reason.MISMATCH -> emptyList()
                        else -> filtered
                    }
                    else -> return filtered
                }
            } finally {
                router.close()
            }
        }
        return filtered
    }
}
