package com.nash.skyos.data

import android.content.Context
import com.nash.skyos.BuildConfig
import de.skydown.godai.sdk.routing.GodaiRouter.Decision
import com.nash.skyos.R
import de.skydown.godai.sdk.Godai
import godai.local.GodaiDraft

/** Only bounded SDK context survives. */
internal class GodaiSDKAdapter private constructor(private val strict: Boolean?, private val input: String) {
    data class Reply(val text: String, val hint: GodaiDialogContext? = null)
    companion object {
        fun parse(question: String): GodaiSDKAdapter? {
            val text = question.trim()
            val command = text.takeWhile { !it.isWhitespace() }
            val strict = when (command.lowercase()) {
                "#fact" -> true
                "#rule" -> false
                else -> if (BuildConfig.DEBUG && BuildConfig.GODAI_ROUTER && !text.startsWith("#")) {
                    return GodaiSDKAdapter(null, question)
                } else return null
            }
            return GodaiSDKAdapter(strict, text.drop(command.length).trim())
        }
    }

    /** Synchronous JNI. The caller owns dispatch and discards cancelled results. */
    fun answer(context: Context, hint: GodaiDialogContext?): Reply? {
        strict?.let { return Reply(explicit(context, it)) }
        GodaiComparison.answer(input)?.let { return Reply(it) }
        val dialog = hint ?: GodaiDialogContext()
        return when (val choice = dialog.route(input)) {
            is Decision.Standard, is Decision.Command -> null
            is Decision.Fact -> {
                val a = choice.answer
                Reply(a.text + "\n\n" + a.source + " · " + a.revision, dialog)
            }
            is Decision.Rule -> Reply(choice.answer.text, dialog)
            is Decision.Abstain -> Reply(context.getString(when {
                choice.status == Godai.Status.CONFLICT || choice.evidence == Godai.Evidence.CONTRADICTION -> R.string.godai_sdk_conflict
                choice.status == Godai.Status.NO_MATCH -> R.string.godai_sdk_missing
                choice.evidence == Godai.Evidence.INSUFFICIENT -> R.string.godai_sdk_insufficient
                else -> R.string.godai_sdk_unavailable
            }))
        }
    }

    private fun explicit(context: Context, strict: Boolean): String {
        val missing = context.getString(if (strict) R.string.godai_sdk_missing else R.string.godai_sdk_insufficient)
        val unavailable = context.getString(R.string.godai_sdk_unavailable)
        if (input.isEmpty()) return missing
        if (input.toByteArray().size > GodaiDraft.MAX_BYTES) return unavailable
        if (!strict) GodaiComparison.answer(input)?.let { return it }
        val answer = if (strict) Godai.ground(input) else Godai.resolve(
            input,
            setOf(Godai.Tool.COMPARE, Godai.Tool.CATEGORIES, Godai.Tool.QUANTITY, Godai.Tool.INSTRUCTIONS),
        )
        return when {
            answer.status == Godai.Status.CONFLICT || answer.evidence == Godai.Evidence.CONTRADICTION ->
                context.getString(R.string.godai_sdk_conflict)
            answer.status == Godai.Status.NO_MATCH || answer.evidence == Godai.Evidence.INSUFFICIENT -> missing
            answer.status != Godai.Status.OK || answer.text.isEmpty() -> unavailable
            strict -> if (answer.evidence == Godai.Evidence.REFERENCE &&
                answer.source.isNotEmpty() && answer.revision.isNotEmpty()
            ) "${answer.text}\n\n${answer.source} · ${answer.revision}" else missing
            answer.evidence == Godai.Evidence.CALCULATED || answer.evidence == Godai.Evidence.DERIVED -> answer.text
            else -> unavailable
        }
    }
}
