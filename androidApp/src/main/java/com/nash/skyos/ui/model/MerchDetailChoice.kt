package com.nash.skyos.ui.model

/** Only presentation inputs cross the cart round trip; never a price or order result. */
internal data class MerchDetailChoice(
    val productId: String,
    val accountId: String,
    val sessionGeneration: Long,
    val size: String,
    val color: String,
    val quantity: Int,
)
