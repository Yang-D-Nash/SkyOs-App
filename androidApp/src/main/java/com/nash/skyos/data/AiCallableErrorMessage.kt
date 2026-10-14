package com.nash.skyos.data

import com.nash.skyos.R

internal object AiCallableErrorMessage {
    fun resourceFor(codeName: String): Int? = when (codeName) {
        "PERMISSION_DENIED" -> R.string.ai_server_access_denied
        "UNAUTHENTICATED" -> R.string.ai_server_sign_in
        "UNAVAILABLE" -> R.string.ai_server_unavailable
        "DEADLINE_EXCEEDED" -> R.string.ai_server_timeout
        "INTERNAL" -> R.string.ai_server_internal
        else -> null
    }
}
