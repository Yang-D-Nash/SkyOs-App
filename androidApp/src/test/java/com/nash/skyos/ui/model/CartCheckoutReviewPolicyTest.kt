package com.nash.skyos.ui.model

import com.skydown.shared.model.CartItem
import com.skydown.shared.model.MerchandiseItem
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/** Actual review state/DTOs only. No ViewModel, repository, payment or account IO. */
class CartCheckoutReviewPolicyTest {
    private fun ready(): CartUiState {
        val product = MerchandiseItem(id = "memory-piece", name = "Memory piece", price = 40.0,
            description = "", imageUrls = emptyList(), available = true)
        return CartUiState(cartRestoring = false, items = listOf(CartItem(product, "M", "Black", 1,
            sku = "memory-sku", unitPrice = 40.0, catalogVariantId = "black-m")),
            name = "Memory buyer", email = "buyer@example.invalid", whatsApp = "memory-contact",
            shippingStreet = "Memory street", shippingAddressExtra = "Floor 1", shippingPostalCode = "00000",
            shippingCity = "Memory city", selectedPaymentMethod = "Stripe")
    }

    @Test fun unchangedSourceAndBenignFeedbackDoNotInvalidateTheReview() {
        val shown = ready()
        assertTrue(CartCheckoutReviewPolicy.sameSource(shown, shown.copy()))
        val feedback = shown.copy(errorMessage = "A local notice", successMessage = "A local success",
            checkoutRecoveryMessage = "A local recovery notice", contactDraftMessage = "Draft feedback",
            hasSavedContact = true)
        assertTrue(CartCheckoutReviewPolicy.sameSource(shown, feedback))
    }

    @Test fun changedSelectionsOrBuyerDraftRequireANewReview() {
        val shown = ready()
        val line = shown.items.single()
        val changed = listOf(
            shown.copy(items = emptyList()),
            shown.copy(items = listOf(line.copy(quantity = 2))),
            shown.copy(items = listOf(line.copy(size = "L"))),
            shown.copy(items = listOf(line.copy(color = "White"))),
            shown.copy(items = listOf(line.copy(unitPrice = 41.0))),
            shown.copy(items = listOf(line.copy(catalogVariantId = "black-l"))),
            shown.copy(items = listOf(line.copy(sku = "other-sku"))),
            shown.copy(items = listOf(line.copy(item = line.item.copy(price = 41.0)))),
            shown.copy(name = "Other memory buyer"), shown.copy(email = "other@example.invalid"),
            shown.copy(whatsApp = "other-contact"), shown.copy(shippingStreet = "Other street"),
            shown.copy(shippingAddressExtra = "Floor 2"), shown.copy(shippingPostalCode = "00001"),
            shown.copy(shippingCity = "Other city"), shown.copy(shippingCountry = "Other country"),
            shown.copy(message = "A different buyer instruction"), shown.copy(selectedPaymentMethod = "PayPal"),
        )
        changed.forEachIndexed { index, current ->
            assertFalse("changed source $index", CartCheckoutReviewPolicy.sameSource(shown, current))
        }
    }

    @Test fun changedCommercePaymentAndAccountFlagsRequireANewReview() {
        val shown = ready()
        val changed = listOf(
            shown.copy(commerceSettings = shown.commerceSettings.copy(
                shipping = shown.commerceSettings.shipping.copy(domesticCost = 9.0))),
            shown.copy(commerceSettings = shown.commerceSettings.copy(
                invoice = shown.commerceSettings.invoice.copy(taxRate = 0.0))),
            shown.copy(paymentMethods = shown.paymentMethods.copy(
                stripe = shown.paymentMethods.stripe.copy(connected = true, enabled = true))),
            shown.copy(paymentMethods = shown.paymentMethods.copy(
                paypal = shown.paymentMethods.paypal.copy(accountHint = "changed-memory-account"))),
            shown.copy(isLoggedIn = false), shown.copy(isAdmin = true), shown.copy(isStoreOpen = false),
        )
        changed.forEachIndexed { index, current ->
            assertFalse("configuration source $index", CartCheckoutReviewPolicy.sameSource(shown, current))
        }
    }

    @Test fun anyPendingBusyOrPersistenceBoundaryBlocksEvenAnOtherwiseEqualSource() {
        val shown = ready()
        val blocked = listOf(shown.copy(directRecoverySummary = "Saved intent"), shown.copy(directRecoveryBusy = true),
            shown.copy(cartRestoring = true), shown.copy(cartNeedsReview = true),
            shown.copy(cartPersistenceMessage = "Memory persistence unavailable"),
            shown.copy(cartPersistenceMessage = ""), shown.copy(hasPendingCheckout = true),
            shown.copy(isSubmitting = true), shown.copy(checkoutRecoveryBusy = true),
            shown.copy(isLoggedIn = false))
        blocked.forEachIndexed { index, current ->
            assertFalse("blocked state $index", CartCheckoutReviewPolicy.sameSource(shown, current))
        }
    }
}
