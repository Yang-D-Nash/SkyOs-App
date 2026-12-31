package de.skydown.godai.sdk

import android.content.Context
import android.os.Looper

object Godai {
    const val VERSION = "1.0.0-RC.1"
    enum class Tool(val flag: Int) { COMPARE(1), CATEGORIES(2), QUANTITY(4), GLOSSARY(8), INSTRUCTIONS(16), FIELDS(32) }
    enum class Status {
        OK, UNAVAILABLE, BUSY, CANCELLED, INPUT_LIMIT, ENGINE_ERROR, INVALID_INPUT,
        CLOSED, TOOL_DENIED, INVALID_MODEL, NO_MATCH, INVALID_CATALOG, CONFLICT, SOURCE_UNAVAILABLE
    }
    enum class Evidence { NONE, DERIVED, INSUFFICIENT, CONTRADICTION, CALCULATED, REFERENCE, UNVERIFIED_ENGINE }
    class Answer internal constructor(
        val status: Status, val evidence: Evidence = Evidence.NONE, val text: String = "",
        val source: String = "", val revision: String = ""
    )

    private val loaded by lazy {
        try {
            System.loadLibrary("godai_sdk_mobile")
            true
        } catch (_: UnsatisfiedLinkError) {
            false
        }
    }
    private external fun resolveNative(input: ByteArray, flags: Int): ByteArray?
    private external fun reviewNative(kind: Int, grants: Int, first: Int, second: Int): Int

    fun resolve(text: String, tools: Set<Tool> = emptySet()): Answer =
        local(text, tools.fold(0) { bits, tool -> bits or tool.flag })

    /** Explicit local reference query. No model invocation, including on a miss. */
    fun ground(text: String): Answer = local(text, 64)

    private fun local(text: String, flags: Int): Answer {
        if (text.length > 2048) return Answer(Status.INPUT_LIMIT)
        val bytes = try {
            text.encodeToByteArray(throwOnInvalidSequence = true)
        } catch (_: java.nio.charset.CharacterCodingException) {
            return Answer(Status.INVALID_INPUT)
        }
        if (bytes.size > 2048) return Answer(Status.INPUT_LIMIT)
        if (!loaded) return Answer(Status.UNAVAILABLE)
        val packet = resolveNative(bytes, flags) ?: return Answer(Status.ENGINE_ERROR)
        if (packet.size !in 4..4096) return Answer(Status.ENGINE_ERROR)
        val status = Status.entries.getOrNull(packet[0].toInt()) ?: return Answer(Status.ENGINE_ERROR)
        val evidence = Evidence.entries.getOrNull(packet[1].toInt()) ?: return Answer(Status.ENGINE_ERROR)
        val fields = packet.decodeToString(startIndex = 2).split('\u0000')
        if (fields.size != 3) return Answer(Status.ENGINE_ERROR)
        return Answer(status, evidence, fields[0], fields[1], fields[2])
    }

    enum class Review { DENIED, CLOSED, INCOMPLETE, MISSING_REQUIRED_SUBTITLES, NO_CONFLICT, DURATION_MISMATCH }
    enum class Requirement { UNKNOWN, REQUIRED, OPTIONAL }
    enum class Availability { UNKNOWN, PRESENT, MISSING }

    fun subtitles(confirmed: Boolean, allowed: Boolean, requirement: Requirement?, availability: Availability?): Review {
        if (!confirmed || !allowed || requirement == null || availability == null || !loaded) return Review.DENIED
        return Review.entries.getOrNull(reviewNative(1, 15, requirement.ordinal, availability.ordinal)) ?: Review.DENIED
    }

    fun duration(confirmed: Boolean, allowed: Boolean, targetSeconds: Int?, actualSeconds: Int?): Review {
        if (!confirmed || !allowed || targetSeconds == null || actualSeconds == null || !loaded) return Review.DENIED
        return Review.entries.getOrNull(reviewNative(2, 15, targetSeconds, actualSeconds)) ?: Review.DENIED
    }
    enum class Model { CHI, KA, KU }
    enum class Budget { READY, MEMORY, THERMAL, POWER, HARDWARE, UNAVAILABLE }
    fun budget(context: Context, model: Model): Budget = model.deviceBudget(context.applicationContext)

    class Cancellation {
        @Volatile var cancelled: Boolean = false
            private set
        fun cancel() { cancelled = true }
    }
    private external fun filenameNative(tier: Int): String?
    private external fun probeNative(tier: Int, fd: Int): Int
    private external fun generateNative(tier: Int, fd: Int, input: ByteArray, turn: ModelTurn): Int

    fun available(context: Context, model: Model): Boolean {
        if (!loaded) return false
        val name = filenameNative(model.ordinal) ?: return false
        return withWeights(context.applicationContext, model, name) { probeNative(model.ordinal, it) == 0 } == true
    }

    fun ask(context: Context, prompt: String, model: Model, cancellation: Cancellation = Cancellation()): Answer {
        if (cancellation.cancelled) return Answer(Status.CANCELLED)
        if (Looper.myLooper() == Looper.getMainLooper() || !loaded) return Answer(Status.UNAVAILABLE)
        if (prompt.isEmpty()) return Answer(Status.INVALID_INPUT)
        if (prompt.length > 2048) return Answer(Status.INPUT_LIMIT)
        val input = try { prompt.encodeToByteArray(throwOnInvalidSequence = true) }
            catch (_: java.nio.charset.CharacterCodingException) { return Answer(Status.INVALID_INPUT) }
        if (input.size > 2048) return Answer(Status.INPUT_LIMIT)
        val app = context.applicationContext
        val name = filenameNative(model.ordinal) ?: return Answer(Status.INVALID_MODEL)
        val turn = ModelTurn(app, model, cancellation)
        val code = withWeights(app, model, name) { generateNative(model.ordinal, it, input, turn) }
            ?: return Answer(Status.UNAVAILABLE)
        if (turn.cancelled()) return Answer(Status.CANCELLED)
        val status = Status.entries.getOrNull(code) ?: Status.ENGINE_ERROR
        if (status != Status.OK) return Answer(status)
        return Answer(status, Evidence.UNVERIFIED_ENGINE, turn.text, "gguf/$name", VERSION)
    }
}
