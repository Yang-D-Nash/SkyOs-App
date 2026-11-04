package com.nash.skyos.ui.model

/** A review is valid only for the exact editable checkout source, never payment authority. */
object CartCheckoutReviewPolicy {
    fun sameSource(shown: CartUiState, current: CartUiState): Boolean {
        if (current.directRecoverySummary != null || current.directRecoveryBusy || current.cartRestoring || current.cartNeedsReview || current.cartPersistenceMessage != null ||
            current.hasPendingCheckout || current.isSubmitting || current.checkoutRecoveryBusy || !current.isLoggedIn) return false
        return shown.items == current.items && shown.name == current.name && shown.email == current.email &&
            shown.whatsApp == current.whatsApp && shown.shippingStreet == current.shippingStreet &&
            shown.shippingAddressExtra == current.shippingAddressExtra && shown.shippingPostalCode == current.shippingPostalCode &&
            shown.shippingCity == current.shippingCity && shown.shippingCountry == current.shippingCountry &&
            shown.message == current.message && shown.selectedPaymentMethod == current.selectedPaymentMethod &&
            shown.commerceSettings == current.commerceSettings && shown.paymentMethods == current.paymentMethods &&
            shown.isLoggedIn == current.isLoggedIn && shown.isAdmin == current.isAdmin && shown.isStoreOpen == current.isStoreOpen
    }
}
