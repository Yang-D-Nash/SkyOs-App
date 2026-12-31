package com.nash.skyos.ui.viewmodel

import android.content.Context
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.nash.skyos.R
import com.nash.skyos.data.GodaiSDKAdapter
import godai.local.GodaiDraft
import godai.local.GodaiResponder
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

/** Owned by the secure dialog, never retained across accounts or backgrounding. */
internal class GodaiHostResponder(private val standard: GodaiResponder) {
    private class Turn(val text: String, loading: String, val cancelled: String) {
        var result by mutableStateOf(loading)
        var pending by mutableStateOf(true)
        var job: Job? = null
        var restore: ((String) -> Unit)? = null
    }

    private var command by mutableStateOf<Turn?>(null)
    private var hint: com.nash.skyos.data.GodaiDialogContext? = null
    val prompt get() = command?.text ?: standard.prompt
    val answer get() = command?.result ?: standard.answer
    val busy get() = command?.pending ?: standard.busy
    val generative get() = command == null && standard.generative
    val profileName get() = standard.profileName

    suspend fun prepareChi(context: Context) = standard.prepareChi(context)

    fun submit(
        scope: CoroutineScope,
        context: Context,
        lookup: String,
        display: String,
        restore: ((String) -> Unit)? = null,
    ) {
        if (busy || !scope.isActive || lookup.toByteArray().size > GodaiDraft.MAX_BYTES) return
        val request = if (lookup == display) GodaiSDKAdapter.parse(lookup) else null
        val seed = hint
        hint = null
        fun submitStandard() {
            command = null
            standard.submit(scope, context, lookup, display, restore)
        }
        if (request == null) return submitStandard()
        val turn = Turn(display, context.getString(R.string.godai_local_loading),
            context.getString(R.string.godai_local_cancelled))
        command = turn
        turn.restore = restore
        val failure = GodaiSDKAdapter.Reply(context.getString(R.string.godai_sdk_unavailable))
        val job = scope.launch(Dispatchers.Main.immediate, start = CoroutineStart.LAZY) {
            val result = try {
                withContext(Dispatchers.Default) { request.answer(context, seed) }
            } catch (cancel: CancellationException) {
                if (command === turn && turn.pending) clear()
                throw cancel
            } catch (_: LinkageError) {
                failure
            } catch (_: Exception) {
                failure
            }
            if (isActive && command === turn && turn.pending) {
                turn.pending = false
                turn.restore = null
                turn.job = null
                if (result == null) return@launch submitStandard()
                standard.clear()
                hint = result.hint
                turn.result = result.text
            }
        }
        turn.job = job
        if (!job.start() && command === turn) clear()
    }

    fun stop() {
        val turn = command ?: return standard.stop()
        if (!turn.pending) return
        turn.pending = false
        turn.result = turn.cancelled
        turn.job?.cancel()
        standard.clear()
        turn.job = null
        turn.restore?.invoke(turn.text)
        turn.restore = null
    }

    fun clear() {
        hint = null
        val old = command
        command = null
        old?.restore = null
        old?.job?.cancel()
        standard.clear()
    }
}
