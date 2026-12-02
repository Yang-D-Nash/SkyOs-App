package com.nash.skyos.data

import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.firestore.FieldValue
import com.google.firebase.firestore.DocumentSnapshot
import com.google.firebase.firestore.FirebaseFirestore
import com.google.firebase.firestore.Source
import com.nash.skyos.model.ai.AiConversationTitleException
import com.nash.skyos.model.ai.AiConversationTitleFailure
import com.nash.skyos.model.ai.AiConversationTitleReceipt
import com.nash.skyos.model.ai.AiConversationTitleRequest
import com.nash.skyos.model.ai.AiConversationTitleValidation
import com.nash.skyos.model.ai.AiConversationTitleWriting
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.tasks.await

/** Online-only, field-specific rename. Never creates a missing document or runs history maintenance. */
class FirestoreAiConversationTitleWriter(private val firestore: FirebaseFirestore = FirebaseFirestore.getInstance()) : AiConversationTitleWriting {
    private data class TransactionResult(val documentId: String? = null,
        val failure: AiConversationTitleFailure? = null, val cloudTitle: String? = null)

    override suspend fun rename(request: AiConversationTitleRequest): AiConversationTitleReceipt {
        if (!AiConversationTitleValidation.valid(request)) throw AiConversationTitleException(AiConversationTitleFailure.Invalid)
        val target = request.target
        currentCoroutineContext().ensureActive()
        assertAccount(request)
        val refs = AiConversationTitleValidation.candidates(target.sessionId).map {
            firestore.collection("users").document(target.userId).collection("aiSessions").document(it)
        }
        val result = firestore.runTransaction { transaction ->
            assertAccount(request)
            val existing = refs.map { transaction.get(it) }.filter { it.exists() }
            if (existing.isEmpty()) return@runTransaction TransactionResult(failure = AiConversationTitleFailure.Missing)
            if (existing.size != 1) return@runTransaction TransactionResult(failure = AiConversationTitleFailure.Conflict)
            val document = existing.single()
            if (document.getString("source") != target.source) return@runTransaction TransactionResult(failure = AiConversationTitleFailure.WrongSource)
            val title = document.getString("title")
            if (title == request.newTitle) return@runTransaction TransactionResult(document.id)
            if (title != request.expectedTitle) return@runTransaction TransactionResult(failure = AiConversationTitleFailure.Conflict, cloudTitle = title)
            assertAccount(request)
            transaction.update(document.reference, mapOf("title" to request.newTitle, "updatedAt" to FieldValue.serverTimestamp()))
            TransactionResult(document.id)
        }.await()
        return readReceipt(request, committedDocumentID(result))
    }

    private fun committedDocumentID(result: TransactionResult): String {
        if (result.failure != null) throw AiConversationTitleException(result.failure, result.cloudTitle)
        return result.documentId ?: throw AiConversationTitleException(AiConversationTitleFailure.Unavailable)
    }

    private suspend fun readReceipt(request: AiConversationTitleRequest, documentId: String): AiConversationTitleReceipt {
        val target = request.target
        // Completion acknowledges the transaction. Only a fresh server read supplies the visible receipt.
        val document = try {
            currentCoroutineContext().ensureActive(); assertAccount(request)
            firestore.collection("users").document(target.userId).collection("aiSessions").document(documentId).get(Source.SERVER).await()
        } catch (cancelled: CancellationException) { throw cancelled }
        catch (_: Exception) { throw AiConversationTitleException(AiConversationTitleFailure.VerificationUnavailable, commitAcknowledged = true) }
        assertAccount(request)
        return receipt(request, documentId, document)
    }

    private fun receipt(request: AiConversationTitleRequest, documentId: String, document: DocumentSnapshot): AiConversationTitleReceipt {
        val target = request.target
        if (!document.exists() || document.metadata.isFromCache || document.metadata.hasPendingWrites()) {
            throw AiConversationTitleException(AiConversationTitleFailure.VerificationUnavailable, commitAcknowledged = true)
        }
        val sourceMatches = document.getString("source") == target.source
        val title = if (sourceMatches) document.getString("title") else null
        val updated = if (sourceMatches && title == request.newTitle) document.getTimestamp("updatedAt")?.toDate()?.time else null
        val failure = when {
            !sourceMatches -> AiConversationTitleException(AiConversationTitleFailure.WrongSource, commitAcknowledged = true)
            title != request.newTitle -> AiConversationTitleException(AiConversationTitleFailure.Conflict, title, commitAcknowledged = true)
            updated == null -> AiConversationTitleException(AiConversationTitleFailure.VerificationUnavailable, commitAcknowledged = true)
            else -> null
        }
        if (failure != null) throw failure
        return AiConversationTitleReceipt(target, documentId, request.newTitle, checkNotNull(updated))
    }

    private fun assertAccount(request: AiConversationTitleRequest) {
        if (FirebaseAuth.getInstance().currentUser?.uid != request.target.userId ||
            AppSessionStore.currentUser.value?.id != request.target.userId ||
            AppSessionStore.sessionGeneration.value != request.target.accountEpoch) {
            throw AiConversationTitleException(AiConversationTitleFailure.AccountChanged)
        }
    }
}
