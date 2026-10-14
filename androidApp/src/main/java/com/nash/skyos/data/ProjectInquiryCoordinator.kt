package com.nash.skyos.data

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext
import kotlinx.coroutines.CancellationException

data class ProjectInquirySubmissionOutcome(
    val receipt: ProjectInquiryReceipt,
    val receiptStoredLocally: Boolean,
)

/** Opt-in orchestration; no live UI or container wiring. */
class ProjectInquiryCoordinator(
    private val store: ProjectInquiryDraftStore,
    private val client: ProjectInquiryClient,
    private val currentUid: () -> String?,
    private val submissionEnabled: () -> Boolean = { false },
) {
    private val mutex = Mutex()

    suspend fun restore(): StoredProjectInquiry? = mutex.withLock {
        val uid = currentUid()
        val stored = withContext(Dispatchers.IO) { store.load(uid) }
        check(currentUid() == uid) { "Account context changed" }
        stored
    }

    suspend fun saveEditing(draft: ProjectInquiryDraft) = mutex.withLock {
        val uid = currentUid()
        withContext(Dispatchers.IO) { store.saveEditing(draft, uid) }
        check(currentUid() == uid) { "Account context changed" }
    }

    suspend fun clearResolvedOrEditing() = mutex.withLock {
        val uid = currentUid()
        withContext(Dispatchers.IO) { store.clearResolvedOrEditing(uid) }
        check(currentUid() == uid) { "Account context changed" }
    }

    /** Manual invocation only; a failed send keeps the journal frozen. */
    suspend fun submitSaved(): ProjectInquirySubmissionOutcome {
        check(mutex.tryLock()) { "Project inquiry operation already running" }
        return try {
        check(submissionEnabled()) { "Project inquiries disabled" }
        currentCoroutineContext().ensureActive()
        val uid = currentUid()
        val stored = withContext(Dispatchers.IO) { store.load(uid) }
        check(currentUid() == uid) { "Account context changed" }
        stored?.receipt?.let { return ProjectInquirySubmissionOutcome(it, true) }
        val draft = withContext(Dispatchers.IO) { store.prepareSubmission(uid) }
        check(currentUid() == uid) { "Account context changed" }
        check(submissionEnabled()) { "Project inquiries disabled" }
        val receipt = client.submit(draft)
        check(currentUid() == uid) { "Account context changed" }
        val persisted = try {
            withContext(Dispatchers.IO) { store.recordReceipt(receipt, draft.clientRequestId, uid) }
            true
        } catch (error: CancellationException) {
            throw error
        } catch (_: Exception) {
            false
        }
        check(currentUid() == uid) { "Account context changed" }
        ProjectInquirySubmissionOutcome(receipt, persisted)
        } finally {
            mutex.unlock()
        }
    }
}
