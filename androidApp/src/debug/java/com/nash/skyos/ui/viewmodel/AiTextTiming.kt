package com.nash.skyos.ui.viewmodel

import android.os.SystemClock
import android.util.Log
import com.nash.skyos.data.AiTextDelivery

/** Debug-only timings for ViewModel state, not pixels rendered or backend latency. */
internal class AiTextTiming private constructor(private val delivery: AiTextDelivery) {
    enum class Source { Delta, Final }
    enum class Outcome { Completed, Blocked, Retryable, Failed, Cancelled }

    private val started = SystemClock.elapsedRealtimeNanos()
    private var feedbackMs: Long? = null
    private var firstTextMs: Long? = null
    private var firstSource: Source? = null
    private var finished = false

    fun feedback() {
        if (!finished && feedbackMs == null) feedbackMs = elapsedMs()
    }

    fun firstText(source: Source) {
        if (finished || firstTextMs != null) return
        firstTextMs = elapsedMs()
        firstSource = source
    }

    fun finish(outcome: Outcome) {
        if (finished) return
        finished = true
        val deliveryLabel = if (delivery == AiTextDelivery.Streaming) "stream" else "complete"
        val sourceLabel = firstSource?.name?.lowercase() ?: "none"
        val summary = "scope=view_model delivery=$deliveryLabel feedback_ms=${feedbackMs ?: "-"} " +
            "first_text_ms=${firstTextMs ?: "-"} first_source=$sourceLabel total_ms=${elapsedMs()} " +
            "outcome=${outcome.name.lowercase()}"
        runCatching { Log.d("GodaiTextTiming", summary) }
    }

    private fun elapsedMs(): Long = (SystemClock.elapsedRealtimeNanos() - started) / 1_000_000L

    companion object {
        fun start(delivery: () -> AiTextDelivery): AiTextTiming? = AiTextTiming(delivery())
    }
}
