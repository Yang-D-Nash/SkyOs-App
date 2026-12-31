package de.skydown.godai.sdk.routing

import de.skydown.godai.sdk.routing.GodaiClarifier.Result
import de.skydown.godai.sdk.routing.GodaiRouter.Decision
import de.skydown.godai.sdk.routing.GodaiRouter.Intent

/** One private conversation. Only the current work item can commit an answer. */
class GodaiDialogue {
    enum class Phase { IDLE, ASKING, AWAITING, CLOSED }
    class Work internal constructor(val turn: GodaiContext.Turn, choices: List<Intent>) {
        val intents: List<Intent> = java.util.Collections.unmodifiableList(choices.toList())
    }
    sealed class Step {
        class Ask(val prompt: GodaiClarifier.Prompt) : Step()
        class Ready(val work: Work) : Step()
        class Terminal(val decision: Decision) : Step()
        object Cancelled : Step()
        object Stale : Step()
        object Closed : Step()
    }

    private val context = GodaiContext(compression = true)
    private val clarifier = GodaiClarifier()
    private var active: Work? = null
    private var state = Phase.IDLE
    val phase: Phase @Synchronized get() = state

    /** Explicit new request, superseding any prompt or unfinished work. */
    @Synchronized fun begin(text: String, language: GodaiClarifier.Language): Step {
        if (state == Phase.CLOSED) return Step.Closed
        active?.let { context.cancel(it.turn) }
        active = null
        val result = clarifier.begin(text, language)
        if (result is Result.Routed) {
            return prepare(text, result.request.orderedIntents.ifEmpty { listOf(result.request.analysis.intent) })
        }
        return resolve(result)
    }

    @Synchronized fun reply(prompt: GodaiClarifier.Prompt, answer: String): Step =
        resolve(clarifier.reply(prompt, answer))

    private fun resolve(result: Result): Step = when (result) {
        is Result.Ask -> { state = Phase.ASKING; Step.Ask(result.prompt) }
        is Result.Selected -> prepare(result.original, listOf(result.intent))
        Result.Cancelled -> { state = Phase.IDLE; Step.Cancelled }
        Result.Closed -> Step.Closed
        Result.Stale, is Result.Routed -> Step.Stale
    }

    private fun prepare(text: String, intents: List<Intent>): Step {
        val turn = context.begin(text)
        val work = when (turn.decision) {
            is Decision.Command, is Decision.Abstain -> {
                state = Phase.IDLE
                return Step.Terminal(turn.decision)
            }
            is Decision.Fact, is Decision.Rule -> Work(turn, emptyList())
            is Decision.Standard -> Work(turn, intents)
        }
        active = work
        state = Phase.AWAITING
        return Step.Ready(work)
    }

    @Synchronized fun finish(work: Work, answer: String? = null): Boolean {
        if (active !== work) return false
        active = null
        state = Phase.IDLE
        return context.finish(work.turn, answer)
    }

    @Synchronized fun cancel(work: Work): Boolean {
        if (active !== work) return false
        context.cancel(work.turn)
        active = null
        state = Phase.IDLE
        return true
    }

    @Synchronized fun clear() {
        if (state == Phase.CLOSED) return
        active = null
        clarifier.clear()
        context.clear()
        state = Phase.IDLE
    }

    @Synchronized fun close() {
        active = null
        clarifier.close()
        context.close()
        state = Phase.CLOSED
    }
}
