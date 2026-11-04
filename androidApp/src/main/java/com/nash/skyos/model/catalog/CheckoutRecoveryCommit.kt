package com.nash.skyos.model.catalog

/** Local recovery ordering only. No payment authority or cross-file atomicity claim. */
object CheckoutRecoveryCommit {
    fun run(isCurrent: () -> Boolean, persist: () -> Unit, finishPending: () -> Unit, publish: () -> Unit) {
        check(isCurrent()) { "Checkout recovery context changed." }
        persist()
        check(isCurrent()) { "Checkout recovery context changed." }
        finishPending()
        check(isCurrent()) { "Checkout recovery context changed." }
        publish()
    }
}
