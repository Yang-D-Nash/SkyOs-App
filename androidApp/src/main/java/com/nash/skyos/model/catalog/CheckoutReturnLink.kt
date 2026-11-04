package com.nash.skyos.model.catalog

import java.net.URI
import java.net.URLDecoder
import java.util.Locale

enum class CheckoutRedirectStatus { Success, Cancel }
data class CheckoutRedirectEvent(val status: CheckoutRedirectStatus, val orderId: String? = null, val sessionId: String? = null)

/** Correlation only, never authentication or proof of payment. */
data class CheckoutReturnContext(val orderId: String, val sessionId: String?) {
    fun accepts(event: CheckoutRedirectEvent): Boolean {
        if (orderId.isEmpty() || event.orderId == null && event.sessionId == null) return false
        if (event.orderId != null && event.orderId != orderId) return false
        if (event.sessionId != null && event.sessionId != sessionId) return false
        return true
    }
}

/** Correlation only. Neither a valid link nor its status proves payment. */
object CheckoutReturnLink {
    fun parse(raw: String): CheckoutRedirectEvent? = runCatching {
        val uri = URI(raw)
        if (!uri.scheme.equals("com.nash.skyos", ignoreCase = true) || uri.rawUserInfo != null || uri.port != -1 ||
            uri.rawPath.orEmpty().let { it.isNotEmpty() && it != "/" }) return null
        val status = when (uri.host?.lowercase(Locale.ROOT)) {
            "checkout-success" -> CheckoutRedirectStatus.Success
            "checkout-cancel" -> CheckoutRedirectStatus.Cancel
            else -> return null
        }
        val parameters = uri.rawQuery?.split('&').orEmpty().map { part ->
            val pair = part.split('=', limit = 2)
            URLDecoder.decode(pair[0], "UTF-8") to URLDecoder.decode(pair.getOrElse(1) { "" }, "UTF-8")
        }
        fun value(key: String): String? {
            val matches = parameters.filter { it.first == key }
            require(matches.size <= 1 && (matches.firstOrNull()?.second?.length ?: 0) <= 256)
            return matches.firstOrNull()?.second?.trim()?.takeIf { it.isNotEmpty() }
        }
        CheckoutRedirectEvent(status, value("orderId"), value("sessionId"))
    }.getOrNull()
}
