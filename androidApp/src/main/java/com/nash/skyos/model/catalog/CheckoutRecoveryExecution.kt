package com.nash.skyos.model.catalog

/** Lifecycle of a checkout status read, not payment or persistence authority. */
object CheckoutRecoveryExecution {
    suspend fun <T> run(isCurrent: () -> Boolean, onBusy: (Boolean) -> Unit, read: suspend () -> T): T? {
        if (!isCurrent()) return null
        onBusy(true)
        try {
            return read()
        } finally {
            // Includes cancellation. An old A operation must not unlock a new A session.
            if (isCurrent()) onBusy(false)
        }
    }
}
