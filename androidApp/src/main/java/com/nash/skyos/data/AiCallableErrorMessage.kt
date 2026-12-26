package com.nash.skyos.data

import com.nash.skyos.R

internal object AiCallableErrorMessage {
    fun resourceFor(codeName: String): Int? = when (codeName) {
        "PERMISSION_DENIED" -> R.string.ai_server_access_denied
        "UNAUTHENTICATED" -> R.string.ai_server_sign_in
        "UNAVAILABLE", "NOT_FOUND", "UNIMPLEMENTED", "FAILED_PRECONDITION" -> R.string.ai_server_unavailable
        "DEADLINE_EXCEEDED" -> R.string.ai_server_timeout
        "RESOURCE_EXHAUSTED" -> R.string.ai_server_limit
        "INVALID_ARGUMENT" -> R.string.ai_server_invalid
        "INTERNAL" -> R.string.ai_server_internal
        else -> null
    }
}
