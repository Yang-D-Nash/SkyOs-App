package com.nash.skyos.ui.viewmodel

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.nash.skyos.data.AppRequestSubmissionClient
import com.nash.skyos.data.ProductionPackageSession
import kotlinx.coroutines.CancellationException
import java.util.UUID

internal class ProductionPackageRequestState(
    private val client: AppRequestSubmissionClient = AppRequestSubmissionClient(),
    private val session: ProductionPackageSession = ProductionPackageSession(),
) {
    var receipt by mutableStateOf<String?>(null)
        private set
    var sending by mutableStateOf(false)
        private set
    var error by mutableStateOf<String?>(null)
        private set
    private var requestId = UUID.randomUUID().toString()
    private var lastFields: Map<String, String>? = null
    private var generation = 0L
    private var accountId: String? = null

    fun observeAccounts(clearDraft: () -> Unit): () -> Unit {
        accountId = session.current?.uid
        reset()
        var active = true
        val unobserve = session.observe { uid ->
            if (active && accountId != uid) {
                accountId = uid
                reset()
                clearDraft()
            }
        }
        return {
            active = false
            unobserve()
            accountId = null
            reset()
        }
    }

    /** Account the current draft belongs to; used to restore a receipt after rotation only for the same account. */
    val accountUid: String? get() = accountId

    /** Shows an already confirmed receipt again after the sheet was recreated (rotation); never re-sends. */
    fun restoreReceipt(value: String, uid: String?) {
        if (uid != null && uid == accountId && receipt == null && !sending) receipt = value
    }

    /** Request ID and the exact fields it was issued for, once a send has started. */
    val pendingRequest: Pair<String, Map<String, String>>? get() = lastFields?.let { requestId to it }

    /**
     * Re-attaches an interrupted send (e.g. rotation) to the same request ID for the same account,
     * so an identical retry is answered by the server's idempotent receipt instead of a second request.
     */
    fun restorePending(id: String, fields: Map<String, String>, uid: String?) {
        if (uid != null && uid == accountId && receipt == null && !sending) {
            requestId = id
            lastFields = fields
        }
    }

    fun reset() {
        generation++
        requestId = UUID.randomUUID().toString()
        lastFields = null
        receipt = null
        sending = false
        error = null
    }

    suspend fun send(id: String, version: String, fields: Map<String, String>) {
        if (sending || receipt != null) return
        val user = session.current
        if (user == null || user.uid != accountId || !user.verified) {
            error = "Bitte melde dich mit einer bestätigten Konto-E-Mail an."
            return
        }
        if (lastFields != fields) {
            requestId = UUID.randomUUID().toString()
            lastFields = fields
        }
        val context = generation
        sending = true
        error = null
        try {
            val result = client.submitProductionPackage(id, version, requestId, fields)
            if (context == generation && session.current?.uid == user.uid) receipt = result
        } catch (cancel: CancellationException) {
            throw cancel
        } catch (_: Exception) {
            if (context == generation && session.current?.uid == user.uid) {
                error = "Anfrage konnte nicht bestätigt werden. Du kannst dieselben Angaben erneut senden."
            }
        } finally {
            if (context == generation) sending = false
        }
    }
}
