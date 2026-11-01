package com.nash.skyos.ui.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.nash.skyos.data.AppContainer
import com.nash.skyos.data.AppCartStore
import com.nash.skyos.data.AppTextResolver
import com.nash.skyos.data.HostedCheckoutSession
import com.nash.skyos.data.ShippingService
import com.nash.skyos.R
import com.nash.skyos.ui.model.CartUiState
import com.google.firebase.firestore.ListenerRegistration
import com.skydown.shared.model.CartItem
import com.skydown.shared.model.ContactRequest
import com.skydown.shared.model.OrderSubmission
import com.skydown.shared.model.ShippingAddressData
import com.skydown.shared.model.isPlatformOwner
import com.skydown.shared.usecase.CartUseCase
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.collect
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

class CartViewModel : ViewModel() {
    private val orderService = AppContainer.orderService
    private val hostedMerchCheckoutClient = AppContainer.hostedMerchCheckoutClient
    private val commerceSettingsRepository = AppContainer.commerceSettingsRepository
    private val merchStoreStatusRepository = AppContainer.merchStoreStatusRepository
    private val paymentMethodsRepository = AppContainer.paymentMethodsRepository
    private var commerceSettingsListener: ListenerRegistration? = null
    private var merchStoreStatusListener: ListenerRegistration? = null
    private var paymentMethodsListener: ListenerRegistration? = null
    private var checkoutOwnerUid: String? = null
    private var checkoutGeneration = -1L
    private val _uiState = MutableStateFlow(
        CartUiState(
            isLoggedIn = false,
        ),
    )
    val uiState: StateFlow<CartUiState> = _uiState.asStateFlow()

    init {
        viewModelScope.launch {
            AppCartStore.persistence.collect { persistence ->
                _uiState.update { it.copy(cartRestoring = persistence.restoring,
                    cartPersistenceMessage = persistence.message) }
            }
        }
        viewModelScope.launch {
            combine(AppContainer.currentUser, AppCartStore.sessionGeneration) { user, generation ->
                user to generation
            }.collect { (user, generation) ->
                if (checkoutOwnerUid != user?.id || checkoutGeneration != generation) {
                    checkoutGeneration = generation
                    checkoutOwnerUid = user?.id
                    val contact = user?.id?.let { uid -> runCatching { com.nash.skyos.data.CheckoutPendingStore.loadContact(uid) } }
                    _uiState.update { it.copy(name = user?.username.orEmpty(), email = user?.email.orEmpty(),
                        whatsApp = user?.whatsApp.orEmpty(), shippingStreet = "", shippingAddressExtra = "",
                        shippingPostalCode = "", shippingCity = "", shippingCountry = AppTextResolver.string(R.string.cart_default_country),
                        message = CartUiState().message, selectedPaymentMethod = "",
                        hasSavedContact = contact?.isFailure == true || contact?.getOrNull() != null,
                        contactDraftMessage = if (contact?.isFailure == true) "Gesicherte Kontaktdaten konnten nicht gelesen werden. Bitte prüfen oder die lokale Kopie löschen." else null) }
                    val persisted = user?.id?.let { uid -> runCatching { com.nash.skyos.data.CheckoutPendingStore.load(uid) } }
                    _uiState.update { it.copy(hasPendingCheckout = persisted?.isFailure == true || persisted?.getOrNull() != null,
                        isSubmitting = false, errorMessage = null, successMessage = null,
                        checkoutRecoveryBusy = false, checkoutRecoveryMessage = if (persisted?.isFailure == true)
                            "Gespeicherter Checkout muss geprüft werden. Bitte keine zweite Bestellung starten." else null) }
                }
                _uiState.update {
                    it.copy(
                        isLoggedIn = user != null,
                        isAdmin = user?.isPlatformOwner == true,
                        shippingCountry = if (it.shippingCountry.isBlank()) {
                            AppTextResolver.string(R.string.cart_default_country)
                        } else {
                            it.shippingCountry
                        },
                    )
                }
            }
        }

        viewModelScope.launch {
            AppCartStore.items.collect { items ->
                _uiState.update { it.copy(items = items) }
            }
        }

        commerceSettingsListener = commerceSettingsRepository.observeSettings { result ->
            result.onSuccess { settings ->
                _uiState.update { it.copy(commerceSettings = settings) }
            }.onFailure { error ->
                _uiState.update {
                    it.copy(errorMessage = error.message ?: AppTextResolver.string(R.string.cart_error_commerce_settings_load_failed))
                }
            }
        }

        merchStoreStatusListener = merchStoreStatusRepository.observeStatus { result ->
            result.onSuccess { status ->
                _uiState.update { it.copy(isStoreOpen = status.isOpen) }
            }.onFailure { error ->
                _uiState.update {
                    it.copy(errorMessage = error.message ?: AppTextResolver.string(R.string.cart_error_store_status_load_failed))
                }
            }
        }

        paymentMethodsListener = paymentMethodsRepository.observeSettings { result ->
            result.onSuccess { settings ->
                _uiState.update { current ->
                    val selected = current.selectedPaymentMethod
                        .takeIf { it.isNotBlank() && settings.checkoutMethodLabels.contains(it) }
                        ?: settings.checkoutMethodLabels.firstOrNull().orEmpty()
                    current.copy(
                        paymentMethods = settings,
                        selectedPaymentMethod = selected,
                    )
                }
            }
        }
    }

    fun updateName(value: String) {
        _uiState.update { it.copy(name = value, errorMessage = null, successMessage = null) }
    }
    fun saveContactDraft() {
        val uid = checkoutOwnerUid ?: return
        if (_uiState.value.isSubmitting) return
        val draft = _uiState.value
        try {
            check(com.google.firebase.auth.FirebaseAuth.getInstance().currentUser?.uid == uid)
            com.nash.skyos.data.CheckoutPendingStore.saveContact(uid, com.nash.skyos.data.CartContactDraft(
                draft.name, draft.email, draft.whatsApp, draft.shippingStreet, draft.shippingAddressExtra,
                draft.shippingPostalCode, draft.shippingCity, draft.shippingCountry))
            _uiState.update { it.copy(hasSavedContact = true, contactDraftMessage = "Kontakt und Lieferadresse verschlüsselt auf diesem Gerät gespeichert.") }
        } catch (error: Exception) {
            android.util.Log.w("CartPersistence", "save_contact_failed: ${error.javaClass.simpleName}")
            _uiState.update { it.copy(contactDraftMessage = "Kontaktdaten konnten nicht sicher gespeichert werden.") }
        }
    }
    fun restoreContactDraft() {
        val uid = checkoutOwnerUid ?: return
        if (_uiState.value.isSubmitting) return
        try {
            check(com.google.firebase.auth.FirebaseAuth.getInstance().currentUser?.uid == uid)
            val draft = com.nash.skyos.data.CheckoutPendingStore.loadContact(uid) ?: error("Kein Entwurf.")
            _uiState.update { it.copy(name = draft.name, email = draft.email, whatsApp = draft.whatsApp,
                shippingStreet = draft.street, shippingAddressExtra = draft.extra, shippingPostalCode = draft.postalCode,
                shippingCity = draft.city, shippingCountry = draft.country,
                contactDraftMessage = "Gesicherte Angaben übernommen. Bitte vor der Bestellung prüfen.") }
        } catch (error: Exception) {
            android.util.Log.w("CartPersistence", "restore_contact_failed: ${error.javaClass.simpleName}")
            _uiState.update { it.copy(contactDraftMessage = "Gesicherte Angaben konnten nicht übernommen werden. Bestehende Eingaben bleiben erhalten.") }
        }
    }
    fun removeContactDraft() {
        val uid = checkoutOwnerUid ?: return
        try {
            check(com.google.firebase.auth.FirebaseAuth.getInstance().currentUser?.uid == uid)
            com.nash.skyos.data.CheckoutPendingStore.removeContact(uid)
            _uiState.update { it.copy(hasSavedContact = false, contactDraftMessage = "Lokale Sicherung gelöscht. Aktuelle Eingaben und Bestellungen bleiben unverändert.") }
        } catch (error: Exception) {
            android.util.Log.w("CartPersistence", "remove_contact_failed: ${error.javaClass.simpleName}")
            _uiState.update { it.copy(contactDraftMessage = "Lokale Sicherung konnte nicht gelöscht werden.") }
        }
    }

    fun updateEmail(value: String) {
        _uiState.update { it.copy(email = value, errorMessage = null, successMessage = null) }
    }

    fun updateWhatsApp(value: String) {
        _uiState.update { it.copy(whatsApp = value, errorMessage = null, successMessage = null) }
    }

    fun updateShippingStreet(value: String) {
        _uiState.update { it.copy(shippingStreet = value, errorMessage = null, successMessage = null) }
    }

    fun updateShippingAddressExtra(value: String) {
        _uiState.update { it.copy(shippingAddressExtra = value, errorMessage = null, successMessage = null) }
    }

    fun updateShippingPostalCode(value: String) {
        _uiState.update { it.copy(shippingPostalCode = value, errorMessage = null, successMessage = null) }
    }

    fun updateShippingCity(value: String) {
        _uiState.update { it.copy(shippingCity = value, errorMessage = null, successMessage = null) }
    }

    fun updateShippingCountry(value: String) {
        _uiState.update { it.copy(shippingCountry = value, errorMessage = null, successMessage = null) }
    }

    fun updateMessage(value: String) {
        _uiState.update { it.copy(message = value, errorMessage = null, successMessage = null) }
    }

    fun selectPaymentMethod(value: String) {
        _uiState.update { it.copy(selectedPaymentMethod = value, errorMessage = null, successMessage = null) }
    }

    fun removeItem(itemId: String, size: String, color: String? = null) {
        if (!cartReadyForMutation()) return
        _uiState.update {
            val updatedItems = CartUseCase.removeItem(
                currentItems = it.items,
                itemId = itemId,
                size = size,
                color = color,
            )
            AppCartStore.setItems(updatedItems)
            it.copy(items = updatedItems)
        }
    }

    fun updateItemQuantity(itemId: String, size: String, color: String? = null, delta: Int) {
        if (!cartReadyForMutation()) return
        if (delta == 0) return
        _uiState.update { state ->
            val updatedItems = state.items.map { cartItem ->
                val sameItem = cartItem.item.id == itemId &&
                    cartItem.size.equals(size, ignoreCase = true) &&
                    cartItem.color.equals(color, ignoreCase = true)
                if (!sameItem) {
                    cartItem
                } else {
                    val nextQuantity = (cartItem.quantity + delta).coerceIn(1, 10)
                    cartItem.copy(quantity = nextQuantity)
                }
            }
            AppCartStore.setItems(updatedItems)
            state.copy(items = updatedItems)
        }
    }

    fun isFormValid(): Boolean {
        val state = _uiState.value
        val persistence = AppCartStore.persistence.value
        if (persistence.restoring || persistence.needsReview || persistence.message != null) return false
        if (state.hasPendingCheckout || state.isSubmitting) return false
        return CartUseCase.validateContact(
            ContactRequest(
                name = state.name,
                email = state.email,
                whatsAppNumber = state.whatsApp,
                message = state.message,
            ),
        ) == null &&
            state.shippingStreet.isNotBlank() &&
            state.shippingPostalCode.isNotBlank() &&
            state.shippingCity.isNotBlank() &&
            state.items.isNotEmpty() &&
            (state.isStoreOpen || state.isAdmin) &&
            (state.paymentMethods.checkoutMethodLabels.isEmpty() || state.selectedPaymentMethod.isNotBlank())
    }

    suspend fun submitOrder(): Result<Unit> {
        val lease = captureCheckoutSession() ?: return Result.failure(IllegalStateException("Bitte Anmeldung prüfen."))
        val state = _uiState.value
        checkoutPreconditionFailure(state)?.let { failure ->
            return failAndReportPrecondition(failure)
        }
        _uiState.update { it.copy(isSubmitting = true, errorMessage = null, successMessage = null) }
        val shippingAddress = composeShippingAddress(state)
        val pricing = pricingSummary(state).getOrElse { error -> return failAndReportSubmission(error) }
        val isZeroCostOrder = pricing.total <= 0.01
        val paymentLine = state.selectedPaymentMethod
            .takeIf { !isZeroCostOrder && it.isNotBlank() }
            ?.let { AppTextResolver.string(R.string.cart_payment_method_line, it) }
            .orEmpty()
        val countryCode = ShippingService.resolveCountryCode(state.shippingCountry)
            .getOrElse { error -> return failAndReportSubmission(error) }
        val submission = buildOrderSubmission(
            state = state,
            shippingAddress = shippingAddress,
            countryCode = countryCode,
            pricing = pricing,
            paymentLine = paymentLine,
        )
        val result = orderService.submitOrder(submission)
        if (!AppCartStore.isCurrent(lease)) return Result.failure(IllegalStateException("Anmeldung hat sich geändert. Bitte Bestellungen prüfen."))
        if (result.isSuccess) {
            AppCartStore.clear()
        }
        finalizeCheckoutState(
            result = result,
            successMessage = if (isZeroCostOrder) {
                AppTextResolver.string(R.string.cart_success_order_confirmed)
            } else {
                AppTextResolver.string(R.string.cart_success_order_submitted)
            },
        )
        return result.map { }
    }

    suspend fun startHostedCheckout(): Result<HostedCheckoutSession> {
        val ownerUid = checkoutOwnerUid ?: return Result.failure(IllegalStateException("Bitte anmelden."))
        val lease = captureCheckoutSession() ?: return Result.failure(IllegalStateException("Bitte Anmeldung prüfen."))
        val state = _uiState.value
        checkoutPreconditionFailure(state)?.let { failure ->
            return failAndReportPrecondition(failure)
        }
        _uiState.update { it.copy(isSubmitting = true, errorMessage = null, successMessage = null) }
        val shippingAddress = composeShippingAddress(state)
        val pricing = pricingSummary(state).getOrElse { error -> return failAndReportSubmission(error) }
        val paymentMethod = state.selectedPaymentMethod.takeIf { it.isNotBlank() }.orEmpty()
        if (paymentMethod !in setOf("Stripe", "Klarna", "PayPal")) {
            return failAndReportSubmission(
                IllegalArgumentException(AppTextResolver.string(R.string.cart_error_checkout_unavailable_short)),
                uiMessage = AppTextResolver.string(R.string.cart_error_hosted_checkout_unavailable),
            )
        }
        val isZeroCostOrder = pricing.total <= 0.01
        val paymentLine = if (isZeroCostOrder) {
            ""
        } else {
            AppTextResolver.string(R.string.cart_payment_method_line, paymentMethod)
        }
        val countryCode = ShippingService.resolveCountryCode(state.shippingCountry)
            .getOrElse { error -> return failAndReportSubmission(error) }
        val submission = buildOrderSubmission(
            state = state,
            shippingAddress = shippingAddress,
            countryCode = countryCode,
            pricing = pricing,
            paymentLine = paymentLine,
        )
        val requestId = java.util.UUID.randomUUID().toString()
        val selection = try { state.items.map { com.nash.skyos.data.CheckoutSelection.from(it) } }
        catch (error: Exception) { return failAndReportSubmission(error) }
        try {
            check(AppCartStore.isCurrent(lease))
            check(com.nash.skyos.data.CheckoutPendingStore.load(ownerUid) == null) { "Offener Checkout muss zuerst geprüft werden." }
            com.nash.skyos.data.CheckoutPendingStore.save(ownerUid, com.nash.skyos.data.CheckoutPendingRecord(requestId, selection = selection))
            _uiState.update { it.copy(hasPendingCheckout = true) }
        } catch (error: Exception) { return failAndReportSubmission(error) }
        val result = hostedMerchCheckoutClient.startCheckout(
            submission = submission,
            paymentMethod = paymentMethod,
            platform = "android",
            requestId = requestId,
            ownerUid = ownerUid,
        )
        if (!AppCartStore.isCurrent(lease)) return Result.failure(IllegalStateException("Anmeldung hat sich geändert. Bitte den Vorgang im ursprünglichen Konto prüfen."))
        if (result.isSuccess) {
            val session = result.getOrThrow()
            try {
                com.nash.skyos.data.CheckoutPendingStore.save(ownerUid,
                    com.nash.skyos.data.CheckoutPendingRecord(requestId, session.orderId, session.sessionId, selection))
            } catch (error: Exception) { return failAndReportSubmission(error) }
            AppCartStore.clear()
        }
        finalizeCheckoutState(
            result = result,
            successMessage = if (isZeroCostOrder) {
                AppTextResolver.string(R.string.cart_success_order_confirmed)
            } else {
                AppTextResolver.string(R.string.cart_success_checkout_opened)
            },
        )
        return result
    }

    fun handleCheckoutRedirect(@Suppress("UNUSED_PARAMETER") status: com.nash.skyos.data.CheckoutRedirectStatus) {
        viewModelScope.launch { verifyPendingCheckout() }
    }

    suspend fun verifyPendingCheckout(discardSelection: Boolean = false): HostedCheckoutSession? {
        val uid = checkoutOwnerUid ?: return null
        val lease = captureCheckoutSession() ?: return null
        if (_uiState.value.checkoutRecoveryBusy || _uiState.value.isSubmitting) return null
        return com.nash.skyos.model.catalog.CheckoutRecoveryExecution.run(
            isCurrent = { AppCartStore.isCurrent(lease) },
            onBusy = { busy -> _uiState.update { it.copy(checkoutRecoveryBusy = busy) } },
        ) { try {
            val pending = com.nash.skyos.data.CheckoutPendingStore.load(uid)
                ?: error("Keine gesicherte Checkout-Zuordnung. Bitte Bestellungen prüfen.")
            val outcome = com.nash.skyos.data.CheckoutPendingVerification().verify(uid, pending)
            check(AppCartStore.isCurrent(lease)) { "Anmeldung hat sich geändert." }
            if (outcome.terminal && !outcome.paid && !discardSelection && pending.selection.isNotEmpty()) {
                check(AppCartStore.items.value.isEmpty()) { "Warenkorb enthält bereits eine Auswahl; nichts wird überschrieben." }
                val restored = com.nash.skyos.data.CheckoutSelectionRevalidation().restore(uid, pending.selection)
                check(AppCartStore.isCurrent(lease) && AppCartStore.items.value.isEmpty()) { "Auswahl hat sich geändert." }
                AppCartStore.setItems(restored)
            }
            if (outcome.terminal) com.nash.skyos.data.CheckoutPendingStore.remove(uid)
            else com.nash.skyos.data.CheckoutPendingStore.save(uid, outcome.record)
            _uiState.update { it.copy(hasPendingCheckout = !outcome.terminal, checkoutRecoveryBusy = false,
                checkoutRecoveryMessage = outcome.message + if (outcome.terminal && !outcome.paid && !discardSelection)
                    " Gesicherte Auswahl mit aktuellen Katalogdaten geprüft; bitte Preise und Angaben erneut kontrollieren." else "",
                successMessage = null, errorMessage = null) }
            outcome.session
        } catch (error: Exception) {
            if (error is kotlinx.coroutines.CancellationException) throw error
            if (AppCartStore.isCurrent(lease)) _uiState.update { it.copy(checkoutRecoveryBusy = false,
                    checkoutRecoveryMessage = "Status oder Auswahl noch nicht abschließend geprüft. Nichts wurde überschrieben. Bitte Bestellungen prüfen; keine zweite Bestellung starten.") }
            null
        } }
    }
    fun closeUnacceptedCheckout() {
        val uid = checkoutOwnerUid ?: return
        val lease = captureCheckoutSession() ?: return
        if (_uiState.value.checkoutRecoveryBusy || _uiState.value.isSubmitting || !_uiState.value.hasPendingCheckout) return
        _uiState.update { it.copy(checkoutRecoveryBusy = true) }
        viewModelScope.launch {
            try {
                val record = com.nash.skyos.data.CheckoutPendingStore.load(uid) ?: error("Zuordnung fehlt.")
                val closed = com.nash.skyos.data.CheckoutPendingVerification().closeUnaccepted(uid, record)
                check(AppCartStore.isCurrent(lease)) { "Anmeldung hat sich geändert." }
                if (closed) {
                    if (record.selection.isNotEmpty()) {
                        check(AppCartStore.items.value.isEmpty()) { "Warenkorb enthält bereits eine Auswahl." }
                        val restored = com.nash.skyos.data.CheckoutSelectionRevalidation().restore(uid, record.selection)
                        check(AppCartStore.isCurrent(lease) && AppCartStore.items.value.isEmpty()) { "Auswahl hat sich geändert." }
                        AppCartStore.setItems(restored)
                    }
                    com.nash.skyos.data.CheckoutPendingStore.remove(uid)
                }
                _uiState.update { it.copy(hasPendingCheckout = !closed, checkoutRecoveryBusy = false,
                    checkoutRecoveryMessage = if (closed) "Nicht angenommene Anfrage serverseitig geschlossen. Bitte Auswahl neu prüfen."
                    else "Es existiert bereits eine Bestellung. Bitte den Serverstatus prüfen; die Bestellung wurde nicht storniert.") }
            } catch (error: Exception) {
                if (error is kotlinx.coroutines.CancellationException) throw error
                if (AppCartStore.isCurrent(lease)) _uiState.update { it.copy(checkoutRecoveryBusy = false,
                    checkoutRecoveryMessage = "Abschluss nicht bestätigt. Vorgang bleibt gesperrt; bitte Bestellungen oder Support prüfen.") }
            } finally {
                if (AppCartStore.isCurrent(lease)) _uiState.update { it.copy(checkoutRecoveryBusy = false) }
            }
        }
    }

    private fun captureCheckoutSession(): AppCartStore.SessionLease? = checkoutOwnerUid?.let { uid ->
        runCatching { AppCartStore.captureSession(uid) }.getOrNull()
    }

    fun clearMessages() {
        _uiState.update { it.copy(errorMessage = null, successMessage = null) }
    }

    override fun onCleared() {
        commerceSettingsListener?.remove()
        commerceSettingsListener = null
        merchStoreStatusListener?.remove()
        merchStoreStatusListener = null
        paymentMethodsListener?.remove()
        paymentMethodsListener = null
        super.onCleared()
    }

    private fun composeShippingAddress(state: CartUiState): String {
        val topLine = state.shippingStreet.trim()
        val extraLine = state.shippingAddressExtra.trim()
        val postalAndCity = listOf(
            state.shippingPostalCode.trim(),
            state.shippingCity.trim(),
        ).filter { it.isNotBlank() }.joinToString(" ")
        val country = state.shippingCountry.trim().ifBlank { AppTextResolver.string(R.string.cart_default_country) }

        return listOf(topLine, extraLine, postalAndCity, country)
            .filter { it.isNotBlank() }
            .joinToString("\n")
    }

    private fun pricingSummary(state: CartUiState): Result<CartPricingSummary> {
        val subtotal = state.items.sumOf { (it.unitPrice ?: it.item.price) * it.quantity }
        val countryCode = ShippingService.resolveCountryCode(state.shippingCountry)
            .getOrElse { return Result.failure(it) }
        val shippingQuote = ShippingService.calculateShippingPrice(
            settings = state.commerceSettings.shipping,
            countryCode = countryCode,
            items = state.items,
            subtotal = subtotal,
        ).getOrElse { return Result.failure(it) }
        val total = subtotal + shippingQuote.price
        val taxRate = state.commerceSettings.invoice.taxRate
        val includedTax = if (taxRate > 0) total * (taxRate / (100.0 + taxRate)) else 0.0

        return Result.success(
            CartPricingSummary(
                subtotal = subtotal,
                shipping = shippingQuote.price,
                taxRate = taxRate,
                includedTax = includedTax,
                total = total,
                zone = shippingQuote.zone,
                countryCode = shippingQuote.countryCode,
            ),
        )
    }

    private fun deriveFulfillmentProvider(items: List<com.skydown.shared.model.CartItem>): String {
        return items.firstOrNull()?.resolvedFulfillmentProvider() ?: "manual"
    }

    private fun buildOrderSubmission(
        state: CartUiState,
        shippingAddress: String,
        countryCode: String,
        pricing: CartPricingSummary,
        paymentLine: String,
    ): OrderSubmission {
        return OrderSubmission(
            userEmail = state.email,
            items = state.items,
            customerName = state.name,
            customerEmail = state.email,
            whatsApp = state.whatsApp,
            shippingAddress = shippingAddress,
            shippingAddressData = ShippingAddressData(
                address1 = state.shippingStreet.trim(),
                address2 = state.shippingAddressExtra.trim(),
                city = state.shippingCity.trim(),
                zip = state.shippingPostalCode.trim(),
                countryCode = countryCode,
                countryName = state.shippingCountry.trim(),
            ),
            shippingZone = pricing.zone.name,
            shippingCountryCode = countryCode,
            message = paymentLine + state.message,
            paymentMethod = state.selectedPaymentMethod,
            paymentStatus = "pending",
            subtotalAmount = pricing.subtotal,
            shippingAmount = pricing.shipping,
            taxRate = pricing.taxRate,
            taxAmount = pricing.includedTax,
            totalAmount = pricing.total,
            fulfillmentProvider = deriveFulfillmentProvider(state.items),
        )
    }

    private fun mixedFulfillmentError(state: CartUiState): String? {
        if (state.items.map { it.resolvedFulfillmentProvider() }.distinct().size > 1) {
            return AppTextResolver.string(R.string.cart_error_mixed_fulfillment)
        }
        return null
    }

    private fun com.skydown.shared.model.CartItem.resolvedFulfillmentProvider(): String {
        return item.fulfillmentProvider.trim().lowercase().takeIf { it == "podpartner" || it == "manual" }
            ?: "invalid"
    }

    private fun checkoutPreconditionFailure(state: CartUiState): CheckoutPreconditionFailure? {
        val persistence = AppCartStore.persistence.value
        if (persistence.restoring || persistence.needsReview || persistence.message != null) return CheckoutPreconditionFailure(
            uiMessage = "Warenkorbsicherung muss zuerst geprüft werden.", throwableMessage = "Warenkorb nicht gesichert.")
        if (state.isSubmitting || state.hasPendingCheckout) return CheckoutPreconditionFailure(
            uiMessage = "Offener Checkout: zuerst den Bestellstatus prüfen.", throwableMessage = "Checkout bereits offen.")
        if (!state.isStoreOpen && !state.isAdmin) {
            return CheckoutPreconditionFailure(
                uiMessage = AppTextResolver.string(R.string.cart_error_store_paused),
                throwableMessage = AppTextResolver.string(R.string.cart_error_store_paused_short),
            )
        }
        val mixedFulfillmentError = mixedFulfillmentError(state)
        if (mixedFulfillmentError != null) {
            return CheckoutPreconditionFailure(
                uiMessage = mixedFulfillmentError,
                throwableMessage = mixedFulfillmentError,
            )
        }
        return null
    }
    private fun cartReadyForMutation(): Boolean {
        val persistence = AppCartStore.persistence.value
        if (!persistence.restoring && !persistence.needsReview) return true
        _uiState.update { it.copy(errorMessage = "Bitte zuerst die Wiederherstellung des Warenkorbs abschließen.") }
        return false
    }
    fun retryCartPersistence() = AppCartStore.retryPersistence()
    fun discardSavedCart() = AppCartStore.discardSavedCart()

    private fun <T> failAndReportPrecondition(failure: CheckoutPreconditionFailure): Result<T> {
        _uiState.update {
            it.copy(
                errorMessage = failure.uiMessage,
                successMessage = null,
            )
        }
        return Result.failure(IllegalStateException(failure.throwableMessage))
    }

    private fun <T> failAndReportSubmission(error: Throwable, uiMessage: String? = error.message): Result<T> {
        _uiState.update {
            it.copy(
                isSubmitting = false,
                errorMessage = uiMessage,
                successMessage = null,
            )
        }
        return Result.failure(error)
    }

    private fun <T> finalizeCheckoutState(result: Result<T>, successMessage: String) {
        _uiState.update { state ->
            state.copy(
                isSubmitting = false,
                items = if (result.isSuccess) emptyList() else state.items,
                selectedPaymentMethod = if (result.isSuccess) {
                    state.paymentMethods.checkoutMethodLabels.firstOrNull().orEmpty()
                } else {
                    state.selectedPaymentMethod
                },
                errorMessage = result.exceptionOrNull()?.message,
                successMessage = if (result.isSuccess) successMessage else null,
            )
        }
    }
}

private data class CartPricingSummary(
    val subtotal: Double,
    val shipping: Double,
    val taxRate: Double,
    val includedTax: Double,
    val total: Double,
    val zone: com.nash.skyos.data.ShippingZone,
    val countryCode: String,
)

private data class CheckoutPreconditionFailure(
    val uiMessage: String,
    val throwableMessage: String,
)
