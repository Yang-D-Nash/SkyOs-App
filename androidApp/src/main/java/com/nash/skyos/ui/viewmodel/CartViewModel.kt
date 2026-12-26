package com.nash.skyos.ui.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.nash.skyos.data.AppContainer
import com.nash.skyos.data.AppCartStore
import com.nash.skyos.data.AppSessionStore
import com.nash.skyos.data.AppTextResolver
import com.nash.skyos.data.HostedCheckoutSession
import com.nash.skyos.data.ShippingService
import com.nash.skyos.R
import com.nash.skyos.ui.model.CartUiState
import com.nash.skyos.ui.model.CartMutationPolicy
import com.nash.skyos.ui.model.CartCheckoutReviewPolicy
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
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.isActive

class CartViewModel : ViewModel() {
    private var savedDirectIntent: com.nash.skyos.model.catalog.DirectOrderIntent? = null
    fun refreshDirectOrderRecovery() {
        if (_uiState.value.directRecoveryBusy) return
        savedDirectIntent = null
        _uiState.update { it.copy(directRecoverySummary = null, directRecoveryRequestID = null, directRecoveryMessage = null) }
        val uid = AppSessionStore.currentUser.value?.id ?: return
        val epoch = AppSessionStore.sessionGeneration.value
        try {
            val saved = com.nash.skyos.data.DirectOrderRecoveryClient.saved(uid)
            val summary = saved?.let(com.nash.skyos.data.DirectOrderRecoveryClient::summary)
            if (AppSessionStore.sessionGeneration.value != epoch) return
            savedDirectIntent = saved
            _uiState.update { it.copy(directRecoverySummary = summary, directRecoveryRequestID = saved?.requestID) }
        } catch (_: Exception) {
            if (AppSessionStore.sessionGeneration.value == epoch) _uiState.update {
                it.copy(directRecoverySummary = "Bestellsicherung benötigt eine Prüfung.",
                    directRecoveryMessage = "Sicherung konnte nicht gelesen werden. Bitte erneut laden oder Support öffnen; keine zweite Bestellung starten.")
            }
        }
    }
    suspend fun resumeDirectOrder(expectedRequestID: String, expectedEpoch: Long, expectedCartEpoch: Long) {
        kotlinx.coroutines.currentCoroutineContext().ensureActive()
        val saved = savedDirectIntent?.takeIf { it.requestID == expectedRequestID } ?: return
        val state = _uiState.value
        if (!com.nash.skyos.model.catalog.DirectOrderResumeAdmission.allows(expectedRequestID, saved.requestID,
            "$expectedEpoch|$expectedCartEpoch", "${AppSessionStore.sessionGeneration.value}|${AppCartStore.sessionGeneration.value}",
            saved.owner, AppSessionStore.currentUser.value?.id, state.directRecoveryBusy,
            state.isSubmitting || state.hasPendingCheckout || state.checkoutRecoveryBusy)) return
        val lease = captureCheckoutSession() ?: return
        val epoch = AppSessionStore.sessionGeneration.value
        val current = { AppCartStore.isCurrent(lease) && AppSessionStore.sessionGeneration.value == epoch &&
            AppSessionStore.currentUser.value?.id == saved.owner }
        _uiState.update { it.copy(directRecoveryBusy = true) }
        try {
            check(current())
            if (!com.nash.skyos.data.DirectOrderRecoveryClient.matches(saved, AppCartStore.items.value)) {
                _uiState.update { it.copy(directRecoveryMessage = "Dein Warenkorb enthält eine andere Auswahl. Nichts wird überschrieben. Bitte Bestellungen oder Support öffnen.") }
                return
            }
            val receipt = com.nash.skyos.data.DirectOrderRecoveryClient.resume(saved)
            kotlinx.coroutines.currentCoroutineContext().ensureActive()
            check(com.nash.skyos.data.DirectOrderRecoveryClient.saved(saved.owner) == saved)
            check(current() && com.nash.skyos.data.DirectOrderRecoveryClient.matches(saved, AppCartStore.items.value))
            val selection = AppCartStore.items.value.map { com.nash.skyos.data.CheckoutSelection.from(it) }
            AppCartStore.commitRecoveredCheckout(lease, emptyList(), selection, isContextCurrent = current) {}
            check(current())
            orderService.acknowledgeDirectOrder(saved.owner, receipt).getOrThrow()
            _uiState.update { it.copy(directRecoveryBusy = false) }
            refreshDirectOrderRecovery()
            _uiState.update { it.copy(successMessage = "Gesicherte Anfrage zugeordnet. Bitte deine Bestellungen prüfen.") }
        } catch (error: Exception) {
            if (error is kotlinx.coroutines.CancellationException) throw error
            if (current()) _uiState.update { it.copy(directRecoveryMessage =
                "Der Abschluss ist noch nicht eindeutig. Die ursprüngliche Anfrage bleibt gesichert. Bitte Bestellungen prüfen; keine zweite Bestellung starten.") }
        } finally { if (current()) _uiState.update { it.copy(directRecoveryBusy = false) } }
    }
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
    private var checkoutAppGeneration = -1L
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
                    cartNeedsReview = persistence.needsReview,
                    cartPersistenceMessage = persistence.message) }
            }
        }
        viewModelScope.launch {
            combine(AppContainer.currentUser, AppCartStore.sessionGeneration, AppSessionStore.sessionGeneration) { user, generation, appGeneration ->
                Triple(user, generation, appGeneration)
            }.collect { (user, generation, appGeneration) ->
                val accountChanged = checkoutOwnerUid != user?.id || checkoutGeneration != generation
                if (accountChanged || checkoutAppGeneration != appGeneration) {
                    savedDirectIntent = null
                    _uiState.update { it.copy(directRecoverySummary = null, directRecoveryRequestID = null,
                        directRecoveryMessage = null, directRecoveryBusy = false) }
                    checkoutGeneration = generation
                    checkoutAppGeneration = appGeneration
                    checkoutOwnerUid = user?.id
                    if (accountChanged) {
                        val contact = user?.id?.let { uid -> runCatching { com.nash.skyos.data.CheckoutPendingStore.loadContact(uid) } }
                        _uiState.update { it.copy(name = user?.username.orEmpty(), email = user?.email.orEmpty(),
                            whatsApp = user?.whatsApp.orEmpty(), shippingStreet = "", shippingAddressExtra = "",
                            shippingPostalCode = "", shippingCity = "", shippingCountry = AppTextResolver.string(R.string.cart_default_country),
                            message = CartUiState().message, selectedPaymentMethod = "",
                            hasSavedContact = contact?.isFailure == true || contact?.getOrNull() != null,
                            contactDraftMessage = if (contact?.isFailure == true) "Gesicherte Kontaktdaten konnten nicht gelesen werden. Bitte prüfen oder die lokale Kopie löschen." else null) }
                    }
                    val persisted = user?.id?.let { uid -> runCatching { com.nash.skyos.data.CheckoutPendingStore.load(uid) } }
                    _uiState.update { it.copy(hasPendingCheckout = persisted?.isFailure == true || persisted?.getOrNull() != null,
                        isSubmitting = false, errorMessage = null, successMessage = null,
                        checkoutCanRestore = false, checkoutCanCloseUnknown = false, checkoutResumeUrl = null,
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
            }.onFailure {
                _uiState.update {
                    it.copy(errorMessage = AppTextResolver.string(R.string.cart_error_commerce_settings_load_failed))
                }
            }
        }

        merchStoreStatusListener = merchStoreStatusRepository.observeStatus { result ->
            result.onSuccess { status ->
                _uiState.update { it.copy(isStoreOpen = status.isOpen) }
            }.onFailure {
                _uiState.update {
                    it.copy(errorMessage = AppTextResolver.string(R.string.cart_error_store_status_load_failed))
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
                    val nextQuantity = CartMutationPolicy.nextQuantity(cartItem.quantity, delta)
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

    suspend fun submitOrder(expectedState: CartUiState, expectedAccountID: String,
        expectedSessionGeneration: Long, expectedCartGeneration: Long): Result<Unit> {
        refreshDirectOrderRecovery()
        if (!isCheckoutReviewCurrent(expectedState, expectedAccountID, expectedSessionGeneration, expectedCartGeneration)) {
            return failAndReportPrecondition(CheckoutPreconditionFailure(
                AppTextResolver.string(R.string.cart_review_changed), AppTextResolver.string(R.string.cart_review_changed)))
        }
        val lease = captureCheckoutSession() ?: return Result.failure(IllegalStateException("Bitte Anmeldung prüfen."))
        val state = expectedState
        checkoutPreconditionFailure(state)?.let { failure ->
            return failAndReportPrecondition(failure)
        }
        _uiState.update { it.copy(isSubmitting = true, errorMessage = null, successMessage = null) }
        val shippingAddress = composeShippingAddress(state)
        val pricing = pricingSummary(state).getOrElse { error ->
            return failAndReportSubmission(error, R.string.checkout_notice_pricing)
        }
        val isZeroCostOrder = pricing.total <= 0.01
        val paymentLine = state.selectedPaymentMethod
            .takeIf { !isZeroCostOrder && it.isNotBlank() }
            ?.let { AppTextResolver.string(R.string.cart_payment_method_line, it) }
            .orEmpty()
        val countryCode = ShippingService.resolveCountryCode(state.shippingCountry)
            .getOrElse { error -> return failAndReportSubmission(error, R.string.checkout_notice_address) }
        val submission = buildOrderSubmission(
            state = state,
            shippingAddress = shippingAddress,
            countryCode = countryCode,
            pricing = pricing,
            paymentLine = paymentLine,
        )
        val result = orderService.submitOrder(submission)
        currentCoroutineContext().ensureActive()
        if (!AppCartStore.isCurrent(lease) || AppSessionStore.currentUser.value?.id != expectedAccountID ||
            AppSessionStore.sessionGeneration.value != expectedSessionGeneration) {
            return Result.failure(IllegalStateException("Anmeldung hat sich geändert. Bitte Bestellungen prüfen."))
        }
        if (result.isSuccess) {
            try {
                val selection = state.items.map { com.nash.skyos.data.CheckoutSelection.from(it) }
                AppCartStore.commitRecoveredCheckout(lease, emptyList(), selection,
                    isContextCurrent = { AppSessionStore.currentUser.value?.id == expectedAccountID &&
                        AppSessionStore.sessionGeneration.value == expectedSessionGeneration }) {}
                check(AppCartStore.isCurrent(lease) && AppSessionStore.sessionGeneration.value == expectedSessionGeneration)
                orderService.acknowledgeDirectOrder(expectedAccountID, result.getOrThrow()).getOrThrow()
            } catch (error: Exception) {
                return failAndReportSubmission(error, R.string.checkout_notice_order_saved_local)
            }
        }
        refreshDirectOrderRecovery()
        finalizeCheckoutState(
            result = result,
            failureMessage = R.string.checkout_notice_order_unknown,
            successMessage = if (isZeroCostOrder) {
                AppTextResolver.string(R.string.cart_success_order_confirmed)
            } else {
                AppTextResolver.string(R.string.cart_success_order_submitted)
            },
        )
        return result.map { }
    }

    suspend fun startHostedCheckout(expectedState: CartUiState, expectedAccountID: String,
        expectedSessionGeneration: Long, expectedCartGeneration: Long): Result<HostedCheckoutSession> {
        refreshDirectOrderRecovery()
        if (!isCheckoutReviewCurrent(expectedState, expectedAccountID, expectedSessionGeneration, expectedCartGeneration)) {
            return failAndReportPrecondition(CheckoutPreconditionFailure(
                AppTextResolver.string(R.string.cart_review_changed), AppTextResolver.string(R.string.cart_review_changed)))
        }
        val ownerUid = checkoutOwnerUid ?: return Result.failure(IllegalStateException("Bitte anmelden."))
        val lease = captureCheckoutSession() ?: return Result.failure(IllegalStateException("Bitte Anmeldung prüfen."))
        val state = expectedState
        checkoutPreconditionFailure(state)?.let { failure ->
            return failAndReportPrecondition(failure)
        }
        _uiState.update { it.copy(isSubmitting = true, errorMessage = null, successMessage = null) }
        val shippingAddress = composeShippingAddress(state)
        val pricing = pricingSummary(state).getOrElse { error ->
            return failAndReportSubmission(error, R.string.checkout_notice_pricing)
        }
        val paymentMethod = state.selectedPaymentMethod.takeIf { it.isNotBlank() }.orEmpty()
        if (paymentMethod !in setOf("Stripe", "Klarna", "PayPal")) {
            return failAndReportSubmission(
                IllegalArgumentException(AppTextResolver.string(R.string.cart_error_checkout_unavailable_short)),
                uiMessage = R.string.cart_error_hosted_checkout_unavailable,
            )
        }
        val isZeroCostOrder = pricing.total <= 0.01
        val paymentLine = if (isZeroCostOrder) {
            ""
        } else {
            AppTextResolver.string(R.string.cart_payment_method_line, paymentMethod)
        }
        val countryCode = ShippingService.resolveCountryCode(state.shippingCountry)
            .getOrElse { error -> return failAndReportSubmission(error, R.string.checkout_notice_address) }
        val submission = buildOrderSubmission(
            state = state,
            shippingAddress = shippingAddress,
            countryCode = countryCode,
            pricing = pricing,
            paymentLine = paymentLine,
        )
        val requestId = java.util.UUID.randomUUID().toString()
        val selection = try { state.items.map { com.nash.skyos.data.CheckoutSelection.from(it) } }
        catch (error: Exception) { return failAndReportSubmission(error, R.string.checkout_notice_start_failed) }
        try {
            check(AppCartStore.isCurrent(lease))
            check(com.nash.skyos.data.CheckoutPendingStore.load(ownerUid) == null) { "Offener Checkout muss zuerst geprüft werden." }
            com.nash.skyos.data.CheckoutPendingStore.save(ownerUid, com.nash.skyos.data.CheckoutPendingRecord(requestId, selection = selection))
            _uiState.update { it.copy(hasPendingCheckout = true, checkoutCanRestore = false,
                checkoutCanCloseUnknown = false, checkoutResumeUrl = null) }
            AppCartStore.commitReservedCheckout(lease, selection) {
                isCurrentCheckoutContext(lease, expectedSessionGeneration)
            }
        } catch (error: Exception) { return failAndReportSubmission(error, R.string.checkout_notice_local) }
        val result = hostedMerchCheckoutClient.startCheckout(
            submission = submission,
            paymentMethod = paymentMethod,
            platform = "android",
            requestId = requestId,
            ownerUid = ownerUid,
        )
        if (!AppCartStore.isCurrent(lease) || AppSessionStore.currentUser.value?.id != expectedAccountID ||
            AppSessionStore.sessionGeneration.value != expectedSessionGeneration) {
            return Result.failure(IllegalStateException("Anmeldung hat sich geändert. Bitte den Vorgang im ursprünglichen Konto prüfen."))
        }
        if (result.isSuccess) {
            val session = result.getOrThrow()
            try {
                com.nash.skyos.data.CheckoutPendingStore.save(ownerUid,
                    com.nash.skyos.data.CheckoutPendingRecord(requestId, session.orderId, session.sessionId, selection))
            } catch (error: Exception) { return failAndReportSubmission(error, R.string.checkout_notice_start_unknown) }
            _uiState.update { it.copy(checkoutResumeUrl = session.checkoutUrl) }
        }
        finalizeCheckoutState(
            result = result,
            failureMessage = R.string.checkout_notice_start_unknown,
            successMessage = if (isZeroCostOrder) {
                AppTextResolver.string(R.string.cart_success_order_confirmed)
            } else {
                AppTextResolver.string(R.string.cart_success_checkout_opened)
            },
        )
        return result
    }

    fun handleCheckoutRedirect(event: com.nash.skyos.data.CheckoutRedirectEvent) {
        val uid = checkoutOwnerUid ?: return
        val lease = captureCheckoutSession() ?: return
        val appEpoch = AppSessionStore.sessionGeneration.value
        if (!isCurrentCheckoutContext(lease, appEpoch)) return
        val pending = runCatching { com.nash.skyos.data.CheckoutPendingStore.load(uid) }.getOrNull() ?: return
        if (!com.nash.skyos.model.catalog.CheckoutReturnContext(pending.orderId.orEmpty(), pending.sessionId).accepts(event)) return
        viewModelScope.launch { if (isCurrentCheckoutContext(lease, appEpoch)) verifyPendingCheckout() }
    }

    suspend fun verifyPendingCheckout(): HostedCheckoutSession? {
        val uid = checkoutOwnerUid ?: return null
        val lease = captureCheckoutSession() ?: return null
        val appEpoch = AppSessionStore.sessionGeneration.value
        val isCurrent = { isCurrentCheckoutContext(lease, appEpoch) }
        if (_uiState.value.checkoutRecoveryBusy || _uiState.value.isSubmitting) return null
        return com.nash.skyos.model.catalog.CheckoutRecoveryExecution.run(
            isCurrent = isCurrent,
            onBusy = { busy -> _uiState.update { it.copy(checkoutRecoveryBusy = busy) } },
        ) { try {
            currentCoroutineContext().ensureActive()
            val pending = com.nash.skyos.data.CheckoutPendingStore.load(uid)
                ?: error("Keine gesicherte Checkout-Zuordnung. Bitte Bestellungen prüfen.")
            check(isCurrent()) { "Anmeldung hat sich geändert." }
            val outcome = com.nash.skyos.data.CheckoutPendingVerification().verify(uid, pending)
            currentCoroutineContext().ensureActive()
            check(isCurrent()) { "Anmeldung hat sich geändert." }
            recordRecoveryOutcome(uid, pending, outcome, lease, appEpoch)
            outcome.session.takeUnless { outcome.terminal }
        } catch (error: Exception) {
            if (error is kotlinx.coroutines.CancellationException) throw error
            currentCoroutineContext().ensureActive()
            reportRecoveryFailure(lease, appEpoch, error)
            null
        } }
    }

    suspend fun restorePendingCheckoutSelection(discardSelection: Boolean = false) {
        val uid = checkoutOwnerUid ?: return
        val lease = captureCheckoutSession() ?: return
        val appEpoch = AppSessionStore.sessionGeneration.value
        val isCurrent = { isCurrentCheckoutContext(lease, appEpoch) }
        val operationContext = currentCoroutineContext()
        val state = _uiState.value
        if (!state.checkoutCanRestore || state.checkoutRecoveryBusy || state.isSubmitting) return
        com.nash.skyos.model.catalog.CheckoutRecoveryExecution.run(
            isCurrent = isCurrent,
            onBusy = { busy -> _uiState.update { it.copy(checkoutRecoveryBusy = busy) } },
        ) { try {
            currentCoroutineContext().ensureActive()
            val pending = com.nash.skyos.data.CheckoutPendingStore.load(uid) ?: error("Zuordnung fehlt.")
            check(isCurrent()) { "Anmeldung hat sich geändert." }
            val outcome = com.nash.skyos.data.CheckoutPendingVerification().verify(uid, pending)
            currentCoroutineContext().ensureActive()
            check(isCurrent()) { "Anmeldung hat sich geändert." }
            if (!outcome.terminal || outcome.paid) {
                recordRecoveryOutcome(uid, pending, outcome, lease, appEpoch)
                return@run
            }
            if (discardSelection) {
                removePendingCheckout(uid, pending.requestId, lease, appEpoch)
            } else {
                val restored = com.nash.skyos.data.CheckoutSelectionRevalidation().restore(uid, pending.selection)
                currentCoroutineContext().ensureActive()
                check(isCurrent()) { "Anmeldung hat sich geändert." }
                AppCartStore.commitRecoveredCheckout(lease, restored, pending.selection,
                    isContextCurrent = { isCurrent() && operationContext.isActive }) {
                    removePendingCheckout(uid, pending.requestId, lease, appEpoch)
                }
            }
            currentCoroutineContext().ensureActive()
            check(isCurrent()) { "Anmeldung hat sich geändert." }
            _uiState.update { it.copy(hasPendingCheckout = false, checkoutCanRestore = false,
                checkoutCanCloseUnknown = false, checkoutResumeUrl = null, errorMessage = null, successMessage = null,
                checkoutRecoveryMessage = if (discardSelection)
                    "Bestätigt abgeschlossene Auswahl freigegeben. Dein aktueller Warenkorb bleibt unverändert."
                else "Auswahl mit aktuellen Katalogdaten zurückgeholt. Bitte Preise, Varianten und Adresse vor einer neuen Bestellung prüfen.") }
        } catch (error: Exception) {
            if (error is kotlinx.coroutines.CancellationException) throw error
            currentCoroutineContext().ensureActive()
            reportRecoveryFailure(lease, appEpoch, error)
        } }
    }

    fun closeUnacceptedCheckout() {
        val uid = checkoutOwnerUid ?: return
        val lease = captureCheckoutSession() ?: return
        val appEpoch = AppSessionStore.sessionGeneration.value
        val isCurrent = { isCurrentCheckoutContext(lease, appEpoch) }
        if (!isCurrent()) return
        if (_uiState.value.checkoutRecoveryBusy || _uiState.value.isSubmitting || !_uiState.value.checkoutCanCloseUnknown) return
        _uiState.update { it.copy(checkoutRecoveryBusy = true) }
        viewModelScope.launch {
            try {
                currentCoroutineContext().ensureActive()
                check(isCurrent()) { "Anmeldung hat sich geändert." }
                val record = com.nash.skyos.data.CheckoutPendingStore.load(uid) ?: error("Zuordnung fehlt.")
                val closed = com.nash.skyos.data.CheckoutPendingVerification().closeUnaccepted(uid, record)
                currentCoroutineContext().ensureActive()
                check(isCurrent()) { "Anmeldung hat sich geändert." }
                check(com.nash.skyos.data.CheckoutPendingStore.load(uid)?.requestId == record.requestId) { "Vorgang hat sich geändert." }
                _uiState.update { it.copy(hasPendingCheckout = true, checkoutRecoveryBusy = false,
                    checkoutCanRestore = closed, checkoutCanCloseUnknown = false, checkoutResumeUrl = null,
                    checkoutRecoveryMessage = if (closed) AppTextResolver.string(R.string.checkout_notice_closed)
                    else "Es existiert bereits eine Bestellung. Bitte den Serverstatus prüfen; die Bestellung wurde nicht storniert.") }
            } catch (error: Exception) {
                if (error is kotlinx.coroutines.CancellationException) throw error
                currentCoroutineContext().ensureActive()
                reportRecoveryFailure(lease, appEpoch, error, unconfirmed = R.string.checkout_notice_close_unknown)
            } finally {
                if (isCurrent()) _uiState.update { it.copy(checkoutRecoveryBusy = false) }
            }
        }
    }

    private fun recordRecoveryOutcome(uid: String, pending: com.nash.skyos.data.CheckoutPendingRecord,
        outcome: com.nash.skyos.data.CheckoutPendingOutcome, lease: AppCartStore.SessionLease, appEpoch: Long) {
        check(isCurrentCheckoutContext(lease, appEpoch)) { "Anmeldung hat sich geändert." }
        check(com.nash.skyos.data.CheckoutPendingStore.load(uid)?.requestId == pending.requestId) { "Vorgang hat sich geändert." }
        if (outcome.terminal && outcome.paid) {
            try { removePendingCheckout(uid, pending.requestId, lease, appEpoch) }
            catch (error: Exception) {
                if (!isCurrentCheckoutContext(lease, appEpoch)) throw error
                throw ConfirmedCheckoutPersistenceFailure(error)
            }
        } else com.nash.skyos.data.CheckoutPendingStore.save(uid, outcome.record)
        check(isCurrentCheckoutContext(lease, appEpoch)) { "Anmeldung hat sich geändert." }
        _uiState.update { it.copy(hasPendingCheckout = !(outcome.terminal && outcome.paid),
            checkoutCanRestore = outcome.terminal && !outcome.paid,
            checkoutCanCloseUnknown = !outcome.terminal && outcome.record.orderId == null,
            checkoutResumeUrl = outcome.session?.checkoutUrl.takeUnless { _ -> outcome.terminal },
            checkoutRecoveryMessage = outcome.message, successMessage = null, errorMessage = null) }
    }

    private fun removePendingCheckout(uid: String, requestId: String, lease: AppCartStore.SessionLease, appEpoch: Long) {
        check(isCurrentCheckoutContext(lease, appEpoch)) { "Anmeldung hat sich geändert." }
        check(com.nash.skyos.data.CheckoutPendingStore.load(uid)?.requestId == requestId) { "Vorgang hat sich geändert." }
        com.nash.skyos.data.CheckoutPendingStore.remove(uid)
        check(isCurrentCheckoutContext(lease, appEpoch)) { "Anmeldung hat sich geändert." }
    }

    private fun reportRecoveryFailure(lease: AppCartStore.SessionLease, appEpoch: Long, failure: Exception,
        unconfirmed: Int = R.string.checkout_notice_check_unknown) {
        if (isCurrentCheckoutContext(lease, appEpoch)) _uiState.update { it.copy(checkoutCanRestore = false,
            checkoutResumeUrl = null, checkoutRecoveryMessage = AppTextResolver.string(
                if (failure is ConfirmedCheckoutPersistenceFailure) R.string.checkout_notice_paid_local else unconfirmed)) }
    }

    private fun isCurrentCheckoutContext(lease: AppCartStore.SessionLease, appEpoch: Long): Boolean =
        AppCartStore.isCurrent(lease) && AppSessionStore.sessionGeneration.value == appEpoch &&
            AppSessionStore.currentUser.value?.id == lease.uid

    fun currentCheckoutResumeUrl(): String? {
        val lease = captureCheckoutSession() ?: return null
        val appEpoch = AppSessionStore.sessionGeneration.value
        val state = _uiState.value
        return state.checkoutResumeUrl.takeIf { state.hasPendingCheckout && !state.checkoutRecoveryBusy &&
            !state.isSubmitting && isCurrentCheckoutContext(lease, appEpoch) }
    }

    fun isCheckoutReviewCurrent(expectedState: CartUiState, expectedAccountID: String,
        expectedSessionGeneration: Long, expectedCartGeneration: Long): Boolean =
        AppSessionStore.currentUser.value?.id == expectedAccountID &&
            AppSessionStore.sessionGeneration.value == expectedSessionGeneration &&
            AppCartStore.sessionGeneration.value == expectedCartGeneration &&
            expectedState.items == AppCartStore.items.value &&
            CartCheckoutReviewPolicy.sameSource(expectedState, _uiState.value)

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
        val state = _uiState.value
        if (CartMutationPolicy.canEdit(persistence.restoring, persistence.needsReview,
                state.isSubmitting, state.checkoutRecoveryBusy, state.hasPendingCheckout)) return true
        _uiState.update { it.copy(errorMessage = if (state.isSubmitting || state.checkoutRecoveryBusy || state.hasPendingCheckout)
            "Der Checkout wird vorbereitet oder geprüft. Bitte zuerst den offenen Vorgang abschließen."
            else "Bitte zuerst die Wiederherstellung des Warenkorbs abschließen.") }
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

    private fun <T> failAndReportSubmission(error: Throwable, uiMessage: Int): Result<T> {
        _uiState.update {
            it.copy(
                isSubmitting = false,
                errorMessage = AppTextResolver.string(uiMessage),
                successMessage = null,
            )
        }
        return Result.failure(error)
    }

    private fun <T> finalizeCheckoutState(result: Result<T>, failureMessage: Int, successMessage: String) {
        _uiState.update { state ->
            state.copy(
                isSubmitting = false,
                items = if (result.isSuccess) emptyList() else state.items,
                selectedPaymentMethod = if (result.isSuccess) {
                    state.paymentMethods.checkoutMethodLabels.firstOrNull().orEmpty()
                } else {
                    state.selectedPaymentMethod
                },
                errorMessage = if (result.isFailure) AppTextResolver.string(failureMessage) else null,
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

private class ConfirmedCheckoutPersistenceFailure(cause: Exception) : IllegalStateException(cause)
