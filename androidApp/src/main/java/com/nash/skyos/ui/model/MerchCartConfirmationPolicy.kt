package com.nash.skyos.ui.model

/** Local feedback sequence, not an addition ID or proof of checkout/payment. No SDK or IO. */
internal data class MerchCartConfirmationPolicy(
    private val presented: Boolean = false,
    private val armed: Boolean = false,
) {
    fun appear(isAdded: Boolean): MerchCartConfirmationPolicy = copy(presented = true, armed = !isAdded)

    fun observe(isAdded: Boolean): MerchCartConfirmationPolicy = when {
        !presented -> copy(armed = false)
        !isAdded -> copy(armed = true)
        else -> this
    }

    fun disappear(): MerchCartConfirmationPolicy = copy(presented = false, armed = false)

    fun allowsAnimation(isAdded: Boolean): Boolean = presented && armed && isAdded
}
