package de.skydown.godai.sdk.routing

import de.skydown.godai.sdk.Godai
import de.skydown.godai.sdk.routing.GodaiRouter.Decision
import de.skydown.godai.sdk.routing.GodaiRouter.Intent
import de.skydown.godai.sdk.routing.GodaiEntityGraph.Result
import de.skydown.godai.sdk.routing.GodaiEntityGraph.Outcome

/** Optional read-only interpretation of existing results. Never authorizes execution. */
object GodaiConfidence {
    enum class Basis {
        COMMAND, GLOSSARY, CALCULATION, DEDUCTION, UNVERIFIED, USER, HISTORY, CONDITIONAL,
        MISSING, CONFLICT, AMBIGUOUS, TIE, TRADEOFF, INFEASIBLE, INVALID, BLOCKED, CLOSED
    }

    fun assess(decision: Decision): Basis = when (decision) {
        is Decision.Command -> Basis.COMMAND
        is Decision.Standard -> Basis.UNVERIFIED
        is Decision.Fact -> with(decision.answer) {
            if (status == Godai.Status.OK && evidence == Godai.Evidence.REFERENCE &&
                text.isNotEmpty() && source.isNotEmpty() && revision.isNotEmpty()) Basis.GLOSSARY else Basis.MISSING
        }
        is Decision.Rule -> with(decision.answer) {
            when {
                status != Godai.Status.OK || text.isEmpty() -> Basis.BLOCKED
                evidence == Godai.Evidence.CALCULATED -> Basis.CALCULATION
                evidence == Godai.Evidence.DERIVED -> Basis.DEDUCTION
                else -> Basis.UNVERIFIED
            }
        }
        is Decision.Abstain -> with(decision) {
            when {
                status == Godai.Status.CLOSED -> Basis.CLOSED
                status == Godai.Status.CONFLICT || evidence == Godai.Evidence.CONTRADICTION -> Basis.CONFLICT
                status == Godai.Status.NO_MATCH || evidence == Godai.Evidence.INSUFFICIENT -> Basis.MISSING
                status == Godai.Status.INVALID_INPUT || status == Godai.Status.INPUT_LIMIT -> Basis.INVALID
                else -> Basis.BLOCKED
            }
        }
    }

    fun assess(turn: GodaiContext.Turn): Basis {
        val ref = turn.reference
        if (turn.decision !is Decision.Standard || ref == null) return assess(turn.decision)
        return if (ref.source.startsWith("session/user/") || ref.source.startsWith("session/graph/"))
            Basis.USER else Basis.HISTORY
    }

    fun assess(result: Result): Basis = when (result) {
        is Result.Routed -> assess(result.decision)
        Result.Closed -> Basis.CLOSED
        Result.Missing -> Basis.MISSING
        Result.Ambiguous -> Basis.AMBIGUOUS
        is Result.Answer -> when {
            result.path == "session/user/dependency/scenario" -> Basis.CONDITIONAL
            result.path.startsWith("session/user/") -> Basis.USER
            else -> Basis.UNVERIFIED
        }
    }

    fun assess(evaluation: GodaiEntityGraph.Evaluation): Basis = when (evaluation.outcome) {
        Outcome.RECOMMENDED -> Basis.CONDITIONAL
        Outcome.TIE -> Basis.TIE
        Outcome.TRADEOFF -> Basis.TRADEOFF
        Outcome.INFEASIBLE -> Basis.INFEASIBLE
        Outcome.INVALID -> Basis.INVALID
        Outcome.MISSING -> Basis.MISSING
        Outcome.INCONSISTENT -> Basis.CONFLICT
        Outcome.CLOSED -> Basis.CLOSED
    }

    /** Precision of the predicted single intent on a labeled sample, never answer correctness. */
    class IntentEstimate internal constructor(val intent: Intent, val correct: Int, val total: Int) {
        val probability: Double get() = (correct + 1.0) / (total + 2.0)
    }

    class Calibration(counts: Map<Intent, Count>) {
        class Count(val correct: Int, val total: Int)
        private val counts = counts.toMap()
        fun estimate(request: GodaiRouter.MultiAnalysis): IntentEstimate? {
            val intent = request.analysis.intent
            if (request.orderedIntents.isNotEmpty() || request.analysis.decision !is Decision.Standard ||
                intent !in listOf(Intent.EXPLANATION, Intent.CREATIVE, Intent.TRANSLATION, Intent.SUMMARY)) return null
            val count = counts[intent] ?: return null
            if (count.total < 10 || count.correct !in 0..count.total) return null
            return IntentEstimate(intent, count.correct, count.total)
        }
    }

    /** Laboratory profile only. Regenerate after router changes with confidence-checks/fit.py. */
    val lab = Calibration(mapOf(
        Intent.EXPLANATION to Calibration.Count(12, 15), Intent.CREATIVE to Calibration.Count(12, 16),
        Intent.TRANSLATION to Calibration.Count(12, 13), Intent.SUMMARY to Calibration.Count(12, 13)
    ))
}
