package com.nash.skyos.model.catalog

import com.skydown.shared.model.CartItem

/** Acceptance ordering for one local addition; adapters own actual device persistence. */
object MerchCartAdditionCommit {
    fun commit(
        items: List<CartItem>,
        isCurrent: () -> Boolean,
        persist: (List<CartItem>) -> Unit,
        publish: (List<CartItem>) -> Unit,
    ) {
        requireCurrent(isCurrent)
        try { persist(items) }
        catch (_: Exception) { throw MerchCartSelectionFailure(MerchCartBlocker.STORAGE) }
        requireCurrent(isCurrent)
        publish(items)
    }

    private fun requireCurrent(isCurrent: () -> Boolean) {
        if (!isCurrent()) throw MerchCartSelectionFailure(MerchCartBlocker.STATE_CHANGED)
    }
}
