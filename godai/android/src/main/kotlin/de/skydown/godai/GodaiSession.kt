package de.skydown.godai

import android.content.Context
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import godai.local.GodaiDraft
import godai.local.GodaiResponder
import godai.local.GodaiResponseResources
import kotlinx.coroutines.CoroutineScope

internal enum class Pad { Letters, Numbers }

/** Owned only by the foreground activity. Never parcel, serialize or retain a previous turn. */
internal class GodaiSession {
    val responder = GodaiResponder(
        GodaiResponseResources(
            loading = R.string.godai_local_loading,
            modelStart = R.string.godai_local_model_start,
            cancelled = R.string.godai_local_cancelled,
            modelError = R.string.godai_local_model_error,
            unavailable = R.string.godai_local_unavailable,
            words = R.string.godai_local_words,
            characters = R.string.godai_local_characters,
            lines = R.string.godai_local_lines,
            mathError = R.string.godai_local_math_error,
            countHint = R.string.godai_local_count_hint,
        ),
    )
    var turn by mutableStateOf(0L)
        private set
    var draft by mutableStateOf(GodaiDraft())
        private set
    var keyboard by mutableStateOf<Pad?>(null)
        private set

    fun showKeyboard(pad: Pad? = Pad.Letters) { keyboard = pad }

    fun calculate() {
        if (draft.text.isNotEmpty() || responder.busy) return
        draft = draft.update("18 * (42 + 8)")
        keyboard = Pad.Numbers
    }

    fun count() {
        if (draft.text.isNotEmpty() || responder.busy) return
        draft = draft.update("#count ")
        keyboard = Pad.Letters
    }

    fun append(symbol: String) {
        draft = draft.append(symbol)
    }

    fun delete() {
        draft = draft.delete()
    }

    fun submit(scope: CoroutineScope, context: Context) {
        if (!draft.canSend || responder.busy) return
        val text = draft.text.trim()
        draft = GodaiDraft()
        responder.submit(scope, context, text, text) { interrupted ->
            if (draft.text.isEmpty()) draft = draft.update(interrupted)
        }
        turn++
        keyboard = null
    }

    fun ask(scope: CoroutineScope, context: Context, lookup: String, label: String) {
        if (responder.busy) return
        responder.submit(scope, context, lookup, label)
        turn++
        keyboard = null
    }

    fun clear() {
        responder.clear()
        turn = 0L
        draft = GodaiDraft()
        keyboard = null
    }
}
