package com.nash.skyos.data.repository

import com.google.firebase.functions.FirebaseFunctionsException
import com.nash.skyos.R
import com.nash.skyos.data.AppTextResolver
import kotlinx.coroutines.CancellationException
import java.net.SocketTimeoutException
import java.net.UnknownHostException

private class ChatCallableFailure(val resource: Int, cause: Throwable) : IllegalStateException(null, cause)

/** Preserve the SDK cause for access handling; never forward its text to the UI. */
internal suspend fun <T> withChatServiceErrors(block: suspend () -> T): T = try {
    block()
} catch (cancel: CancellationException) {
    throw cancel
} catch (error: FirebaseFunctionsException) {
    throw ChatCallableFailure(chatErrorResource(error), error)
}

internal fun chatFailureMessage(error: Throwable): String =
    AppTextResolver.string(chatErrorResource(error))

private fun chatErrorResource(error: Throwable): Int = when (error) {
    is ChatCallableFailure -> error.resource
    is SocketTimeoutException -> R.string.chat_external_timeout
    is UnknownHostException -> R.string.chat_external_unavailable
    is FirebaseFunctionsException -> when (error.code) {
        FirebaseFunctionsException.Code.UNAUTHENTICATED -> R.string.chat_external_session
        FirebaseFunctionsException.Code.PERMISSION_DENIED -> R.string.chat_external_denied
        FirebaseFunctionsException.Code.UNAVAILABLE, FirebaseFunctionsException.Code.UNIMPLEMENTED -> R.string.chat_external_unavailable
        FirebaseFunctionsException.Code.DEADLINE_EXCEEDED -> R.string.chat_external_timeout
        FirebaseFunctionsException.Code.RESOURCE_EXHAUSTED -> R.string.chat_external_limit
        FirebaseFunctionsException.Code.ABORTED, FirebaseFunctionsException.Code.ALREADY_EXISTS, FirebaseFunctionsException.Code.FAILED_PRECONDITION -> R.string.chat_external_changed
        FirebaseFunctionsException.Code.NOT_FOUND -> R.string.chat_external_missing
        FirebaseFunctionsException.Code.INVALID_ARGUMENT -> R.string.chat_external_invalid
        else -> R.string.chat_external_generic
    }
    else -> R.string.chat_external_generic
}
