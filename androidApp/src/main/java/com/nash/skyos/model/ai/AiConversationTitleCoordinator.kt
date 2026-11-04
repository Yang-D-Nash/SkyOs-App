package com.nash.skyos.model.ai

import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

/** Reusable injected feature coordinator. A listener is never a rename acknowledgement. */
class AiConversationTitleCoordinator(private val writer: AiConversationTitleWriting,
    private val currentTarget: () -> AiConversationTitleTarget?) {
    private val mutable = MutableStateFlow(AiConversationTitleState())
    val state: StateFlow<AiConversationTitleState> = mutable.asStateFlow()
    private var active: AiConversationTitleTarget? = null
    private var serial = 0L
    private val overlay = AiConversationTitleOverlay()
    val pending: Boolean get() = state.value.phase == AiConversationTitlePhase.Pending

    @Synchronized fun activate(target: AiConversationTitleTarget?) {
        if (active == target) return
        active = target; serial++; overlay.reset()
        mutable.value = AiConversationTitleState()
    }

    @Synchronized private fun begin(request: AiConversationTitleRequest, online: Boolean,
        visibleTitle: String): Long? {
        if (currentTarget() != request.target) { activate(currentTarget()); return null }
        activate(request.target)
        if (pending) return null
        val failure = when {
            !AiConversationTitleValidation.valid(request) -> AiConversationTitleFailure.Invalid
            !online -> AiConversationTitleFailure.Offline
            else -> null
        }
        val attempt = ++serial
        mutable.value = AiConversationTitleState(if (failure == null) AiConversationTitlePhase.Pending else AiConversationTitlePhase.Failed,
            target = request.target, attempt = attempt, failure = failure)
        if (failure != null) return null
        overlay.begin(request.target, visibleTitle)
        return attempt
    }

    suspend fun rename(request: AiConversationTitleRequest, online: Boolean, visibleTitle: String): AiConversationTitleReceipt? {
        val attempt = begin(request, online, visibleTitle) ?: return null
        return try {
            val receipt = writer.rename(request)
            complete(request.target, attempt, receipt)
        } catch (cancelled: CancellationException) {
            fail(request.target, attempt, AiConversationTitleException(AiConversationTitleFailure.Unavailable))
            throw cancelled
        } catch (error: Exception) {
            fail(request.target, attempt, error as? AiConversationTitleException
                ?: AiConversationTitleException(AiConversationTitleFailure.Unavailable))
            null
        }
    }

    @Synchronized private fun accepts(target: AiConversationTitleTarget, attempt: Long): Boolean {
        if (currentTarget() != target) { activate(currentTarget()); return false }
        return active == target && serial == attempt
    }

    @Synchronized private fun complete(target: AiConversationTitleTarget, attempt: Long,
        receipt: AiConversationTitleReceipt): AiConversationTitleReceipt? {
        if (!accepts(target, attempt)) return null
        if (receipt.target != target) {
            fail(target, attempt, AiConversationTitleException(AiConversationTitleFailure.Unavailable)); return null
        }
        overlay.finish(receipt)
        mutable.value = AiConversationTitleState(AiConversationTitlePhase.Confirmed, target, attempt, receipt)
        return receipt
    }

    @Synchronized private fun fail(target: AiConversationTitleTarget, attempt: Long, error: AiConversationTitleException) {
        if (!accepts(target, attempt)) return
        overlay.finish(null)
        mutable.value = AiConversationTitleState(if (error.reason == AiConversationTitleFailure.Conflict)
            AiConversationTitlePhase.Conflict else AiConversationTitlePhase.Failed, target = target, attempt = attempt,
            failure = error.reason, cloudTitle = error.cloudTitle, commitAcknowledged = error.commitAcknowledged)
    }

    @Synchronized fun headerTitle(sessionId: String, source: String, title: String, updatedAtEpochMillis: Long,
        authoritative: Boolean): String {
        val target = currentTarget() ?: return title
        if (active != target) { activate(target); return title }
        return overlay.title(target, sessionId, source, title, updatedAtEpochMillis, authoritative)
    }
}
