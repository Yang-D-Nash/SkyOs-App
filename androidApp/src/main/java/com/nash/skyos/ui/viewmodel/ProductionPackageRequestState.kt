package com.nash.skyos.ui.viewmodel

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.google.firebase.auth.FirebaseAuth
import com.nash.skyos.data.AppRequestSubmissionClient
import kotlinx.coroutines.CancellationException
import java.util.UUID

internal class ProductionPackageRequestState(
    private val client: AppRequestSubmissionClient = AppRequestSubmissionClient(),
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

    fun reset() {
        generation++
        requestId = UUID.randomUUID().toString()
        lastFields = null
        receipt = null
        sending = false
        error = null
    }

    suspend fun send(id: String, version: String, fields: Map<String, String>, accountId: String?) {
        if (sending || receipt != null) return
        val auth = FirebaseAuth.getInstance()
        val user = auth.currentUser
        if (user == null || user.uid != accountId || !user.isEmailVerified) {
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
            if (context == generation && auth.currentUser?.uid == user.uid) receipt = result
        } catch (cancel: CancellationException) {
            throw cancel
        } catch (_: Exception) {
            if (context == generation && auth.currentUser?.uid == user.uid) {
                error = "Anfrage konnte nicht bestätigt werden. Du kannst dieselben Angaben erneut senden."
            }
        } finally {
            if (context == generation) sending = false
        }
    }
}
