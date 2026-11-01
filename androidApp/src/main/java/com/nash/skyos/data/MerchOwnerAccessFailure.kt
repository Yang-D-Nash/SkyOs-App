package com.nash.skyos.data

import com.google.firebase.firestore.FirebaseFirestoreException
import com.google.firebase.functions.FirebaseFunctionsException

object MerchOwnerAccessFailure {
    fun isDenied(error: Throwable): Boolean = when (error) {
        is FirebaseFirestoreException -> error.code == FirebaseFirestoreException.Code.PERMISSION_DENIED ||
            error.code == FirebaseFirestoreException.Code.UNAUTHENTICATED
        is FirebaseFunctionsException -> error.code == FirebaseFunctionsException.Code.PERMISSION_DENIED ||
            error.code == FirebaseFunctionsException.Code.UNAUTHENTICATED
        else -> false
    }
}
