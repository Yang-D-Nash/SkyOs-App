package com.nash.skyos.data

import android.net.Uri
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow

typealias CheckoutRedirectStatus = com.nash.skyos.model.catalog.CheckoutRedirectStatus
typealias CheckoutRedirectEvent = com.nash.skyos.model.catalog.CheckoutRedirectEvent

object CheckoutRedirectStore {
    private val _latestEvent = MutableStateFlow<CheckoutRedirectEvent?>(null)
    val latestEvent: StateFlow<CheckoutRedirectEvent?> = _latestEvent

    fun handle(uri: Uri?): Boolean {
        val event = com.nash.skyos.model.catalog.CheckoutReturnLink.parse(uri?.toString() ?: return false) ?: return false
        _latestEvent.value = event
        return true
    }

    fun clear() {
        _latestEvent.value = null
    }
}
