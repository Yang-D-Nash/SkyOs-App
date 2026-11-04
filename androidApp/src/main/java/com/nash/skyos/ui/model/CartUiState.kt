package com.nash.skyos.ui.model

import com.nash.skyos.data.CommerceSettings
import com.nash.skyos.data.PaymentMethodsSettings
import com.skydown.shared.model.CartItem

data class CartUiState(
    val directRecoverySummary: String? = null,
    val directRecoveryRequestID: String? = null,
    val directRecoveryMessage: String? = null,
    val directRecoveryBusy: Boolean = false,
    val isLoggedIn: Boolean = true,
    val isAdmin: Boolean = false,
    val isStoreOpen: Boolean = true,
    val items: List<CartItem> = emptyList(),
    val name: String = "",
    val email: String = "",
    val whatsApp: String = "",
    val shippingStreet: String = "",
    val shippingAddressExtra: String = "",
    val shippingPostalCode: String = "",
    val shippingCity: String = "",
    val shippingCountry: String = "Deutschland",
    val message: String = "Ich interessiere mich fuer die Artikel in meinem Warenkorb.",
    val selectedPaymentMethod: String = "",
    val isSubmitting: Boolean = false,
    val cartRestoring: Boolean = true,
    val cartNeedsReview: Boolean = false,
    val cartPersistenceMessage: String? = null,
    val hasSavedContact: Boolean = false,
    val contactDraftMessage: String? = null,
    val hasPendingCheckout: Boolean = false,
    val checkoutRecoveryBusy: Boolean = false,
    val checkoutRecoveryMessage: String? = null,
    val checkoutCanRestore: Boolean = false,
    val checkoutCanCloseUnknown: Boolean = false,
    val checkoutResumeUrl: String? = null,
    val errorMessage: String? = null,
    val successMessage: String? = null,
    val commerceSettings: CommerceSettings = CommerceSettings(),
    val paymentMethods: PaymentMethodsSettings = PaymentMethodsSettings(),
) {
    val canEditSelection: Boolean get() = CartMutationPolicy.canEdit(cartRestoring, cartNeedsReview,
        isSubmitting, checkoutRecoveryBusy || directRecoveryBusy, hasPendingCheckout || directRecoverySummary != null)
}
