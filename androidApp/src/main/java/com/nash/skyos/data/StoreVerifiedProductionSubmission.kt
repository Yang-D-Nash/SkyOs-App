package com.nash.skyos.data

import com.google.firebase.FirebaseApp
import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.functions.FirebaseFunctions
import com.google.firebase.functions.HttpsCallableResult
import com.google.firebase.remoteconfig.FirebaseRemoteConfig
import kotlinx.coroutines.tasks.await

internal class StoreVerifiedProductionSubmission(private val functions: FirebaseFunctions) {
    suspend fun submit(inquiry: Map<String, Any>): HttpsCallableResult {
        val auth = FirebaseAuth.getInstance()
        val uid = checkNotNull(auth.currentUser?.uid)
        val challenge = functions.getHttpsCallable("issueProductionStoreChallenge")
            .call(mapOf("inquiry" to inquiry)).await().data as? Map<*, *> ?: error("Keine Challenge")
        val id = challenge["challengeId"] as? String ?: error("Keine Challenge-ID")
        val hash = challenge["requestHash"] as? String ?: error("Kein Challenge-Wert")
        check(auth.currentUser?.uid == uid)
        val app = FirebaseApp.getInstance()
        val number = app.options.gcmSenderId?.toLongOrNull() ?: error("Keine Projektnummer")
        val token = PlayStoreBuildEvidence(app.applicationContext, number).collect(hash)
        check(auth.currentUser?.uid == uid)
        return functions.getHttpsCallable("submitStoreVerifiedProductionInquiry")
            .call(mapOf("inquiry" to inquiry, "challengeId" to id, "evidence" to token)).await()
    }

    companion object {
        fun required(): Boolean {
            val value = FirebaseRemoteConfig.getInstance().getValue("production_store_proof_required")
            return value.source == FirebaseRemoteConfig.VALUE_SOURCE_REMOTE && value.asBoolean()
        }
    }
}
