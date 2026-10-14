package com.nash.skyos.data

import android.content.Context
import android.util.AtomicFile
import java.io.File
import kotlinx.serialization.Serializable
import kotlinx.serialization.encodeToString
import kotlinx.serialization.json.Json

@Serializable
data class StoredProjectInquiry(
    val version: Int = 1,
    val ownerUid: String?,
    val draft: ProjectInquiryDraft,
    val frozen: Boolean,
    val receipt: ProjectInquiryReceipt? = null,
)

/** Private, non-backed-up journal. Invoke file operations off the UI thread. */
class ProjectInquiryDraftStore(context: Context) {
    private val file = AtomicFile(File(context.applicationContext.noBackupFilesDir, "project-inquiry-v1.json"))
    private val json = Json { encodeDefaults = true }

    fun load(ownerUid: String?): StoredProjectInquiry? = synchronized(lock) {
        if (!file.baseFile.exists() && !File(file.baseFile.path + ".bak").exists()) return@synchronized null
        val bytes = file.readFully()
        check(bytes.size <= 65_536) { "Invalid stored inquiry" }
        val stored = json.decodeFromString<StoredProjectInquiry>(bytes.toString(Charsets.UTF_8))
        check(stored.version == 1 && (stored.receipt == null || stored.frozen)) { "Invalid stored inquiry" }
        check(stored.ownerUid == ownerUid) { "Inquiry belongs to another account context" }
        stored
    }

    fun saveEditing(draft: ProjectInquiryDraft, ownerUid: String?) = synchronized(lock) {
        check(load(ownerUid)?.frozen != true) { "Submission is locked" }
        write(StoredProjectInquiry(ownerUid = ownerUid, draft = draft, frozen = false))
    }

    /** Persist the immutable snapshot before sending; failures must not silently unlock it. */
    fun prepareSubmission(ownerUid: String?): ProjectInquiryDraft = synchronized(lock) {
        val stored = checkNotNull(load(ownerUid))
        check(stored.receipt == null) { "Inquiry already received" }
        stored.draft.payload()
        write(stored.copy(frozen = true))
        stored.draft
    }

    fun recordReceipt(receipt: ProjectInquiryReceipt, clientRequestId: String, ownerUid: String?) = synchronized(lock) {
        val stored = checkNotNull(load(ownerUid))
        check(stored.frozen && stored.draft.clientRequestId == clientRequestId) { "Invalid receipt context" }
        write(stored.copy(receipt = receipt))
    }

    fun clearResolvedOrEditing(ownerUid: String?) = synchronized(lock) {
        val stored = load(ownerUid) ?: return@synchronized
        check(!stored.frozen || stored.receipt != null) { "Pending submission cannot be discarded" }
        file.delete()
        check(!file.baseFile.exists() && !File(file.baseFile.path + ".bak").exists() &&
            !File(file.baseFile.path + ".new").exists()) { "Local inquiry could not be deleted" }
    }

    private fun write(stored: StoredProjectInquiry) {
        val bytes = json.encodeToString(stored).toByteArray(Charsets.UTF_8)
        check(bytes.size <= 65_536) { "Inquiry too large for local journal" }
        val stream = file.startWrite()
        try {
            stream.write(bytes)
            file.finishWrite(stream)
        } catch (error: Throwable) {
            file.failWrite(stream)
            throw error
        }
    }

    private companion object { val lock = Any() }
}
