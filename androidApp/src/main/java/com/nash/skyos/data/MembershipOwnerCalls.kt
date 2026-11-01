package com.nash.skyos.data

import com.google.firebase.functions.FirebaseFunctions
import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.functions.HttpsCallableResult
import kotlinx.coroutines.tasks.await

/** One dispatch only: never retry a membership mutation after an uncertain reply. */
class MembershipOwnerCalls {
    private val functions = FirebaseFunctions.getInstance("us-central1")
    suspend fun call(functionName: String, payload: Any): HttpsCallableResult {
        val session = OwnerOperationSession { FirebaseAuth.getInstance().currentUser?.uid }
        return session.run { functions.getHttpsCallable(functionName).call(payload).await() }
    }
}
