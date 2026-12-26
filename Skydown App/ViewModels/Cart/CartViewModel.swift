//
//  cartViewModel.swift
//  Skydown App
//
//  Created by Yang D. Nash on 19.08.25.
//

import Foundation
import Combine

@MainActor
class CartViewModel: ObservableObject {
    @Published private(set) var directRecoverySummary: String?
    @Published private(set) var directRecoveryRequestID: UUID?
    @Published private(set) var directRecoveryBusy = false
    @Published private(set) var directRecoveryMessage: String?
    private var savedDirectIntent: DirectOrderIntent?
    var directRecoveryCanResume: Bool { savedDirectIntent != nil && !directRecoveryBusy && hasCurrentAccountContext && !needsCheckoutCartRecovery && checkoutRequestID == nil }

    func refreshDirectOrderRecovery() {
        guard !directRecoveryBusy else { return }
        savedDirectIntent = nil; directRecoveryRequestID = nil; directRecoverySummary = nil; directRecoveryMessage = nil
        guard hasCurrentAccountContext, let uid = authManager.userSession?.id else { return }
        let epoch = authManager.currentSessionIdentity
        do {
            let saved = try DirectOrderRecoveryClient.saved(owner: uid)
            let summary = try saved.map(DirectOrderRecoveryClient.summary)
            guard authManager.currentSessionIdentity == epoch else { return }
            savedDirectIntent = saved; directRecoveryRequestID = saved?.requestID; directRecoverySummary = summary
        } catch {
            guard authManager.currentSessionIdentity == epoch else { return }
            directRecoverySummary = "Bestellsicherung benötigt eine Prüfung."
            directRecoveryMessage = "Die Sicherung konnte nicht gelesen werden. Bitte erneut laden oder Support öffnen; keine zweite Bestellung starten."
        }
    }

    func resumeDirectOrder(expectedRequestID: UUID, expectedEpoch: UUID) async {
        guard !Task.isCancelled else { return }
        guard let saved = savedDirectIntent, DirectOrderResumeAdmission.allows(
            expectedRequest: expectedRequestID.uuidString, currentRequest: saved.requestID.uuidString,
            expectedEpoch: expectedEpoch.uuidString, currentEpoch: authManager.currentSessionIdentity.uuidString,
            owner: saved.owner, currentOwner: authManager.userSession?.id, busy: directRecoveryBusy,
            blocked: !directRecoveryCanResume) else { return }
        let epoch = authManager.currentSessionIdentity
        directRecoveryBusy = true
        defer { if authManager.currentSessionIdentity == epoch { directRecoveryBusy = false } }
        do {
            guard try DirectOrderRecoveryClient.matches(saved, cart: items) else {
                directRecoveryMessage = "Dein Warenkorb enthält eine andere Auswahl. Nichts wird überschrieben. Bitte Bestellungen oder Support öffnen."
                return
            }
            let order = try await DirectOrderRecoveryClient.resume(saved)
            guard !Task.isCancelled, authManager.currentSessionIdentity == epoch, hasCurrentAccountContext else { return }
            guard try DirectOrderRecoveryClient.saved(owner: saved.owner) == saved else { throw DirectOrderJournalFailure.conflictingIntent }
            guard try DirectOrderRecoveryClient.matches(saved, cart: items) else { throw DirectOrderJournalFailure.conflictingIntent }
            try checkoutResume.commitCartAddition([], expectedUID: saved.owner)
            guard authManager.currentSessionIdentity == epoch else { return }
            loadingSavedCart = true; items.removeAll(); loadingSavedCart = false
            try orderService.acknowledgeDirectOrder(owner: saved.owner, orderID: order)
            directRecoveryBusy = false
            refreshDirectOrderRecovery()
            showUserToast("Gesicherte Anfrage zugeordnet. Bitte deine Bestellungen prüfen.", style: .success)
        } catch {
            guard !Task.isCancelled, authManager.currentSessionIdentity == epoch else { return }
            directRecoveryMessage = "Der Abschluss ist noch nicht eindeutig. Die ursprüngliche Anfrage bleibt gesichert. Bitte Bestellungen prüfen; keine zweite Bestellung starten."
        }
    }
    struct CartHandoverContext: Equatable {
        let itemName: String
        let variantSummary: String
    }

    @Published var items: [CartItem] = [] {
        didSet {
            if !loadingSavedCart, observedUID == authManager.userSession?.id {
                checkoutResume.saveCart(items)
            }
        }
    }
    @Published var userEmail: String = ""
    @Published var handoverContext: CartHandoverContext?
    var needsCheckoutCartRecovery: Bool { checkoutResume.pending || checkoutResume.storageBlocked }

    @Published var toastMessage = ""
    @Published var showToast = false
    @Published var toastStyle: ToastStyle = .success

    private let authManager: AuthManager
    private let orderService: OrderServicing
    private let hostedCheckoutService: HostedCheckoutServicing
    let checkoutResume: CheckoutResumeStore
    private var recoveryObservation: AnyCancellable?
    private var authSessionObservation: AnyCancellable?
    private var loadingSavedCart = false
    private var sessionIdentity = UUID()
    private var observedUID: String?
    private var observedAuthEpoch: UUID
    private var checkoutRequestID: UUID?

    var hasPendingCheckoutForCurrentAccount: Bool {
        guard hasCurrentAccountContext, let uid = authManager.userSession?.id else { return false }
        return checkoutResume.uid == uid && checkoutResume.pending
    }

    private var hasCurrentAccountContext: Bool {
        guard let uid = authManager.userSession?.id, !uid.isEmpty else { return false }
        return observedUID == uid && observedAuthEpoch == authManager.currentSessionIdentity &&
            checkoutResume.uid == uid && !loadingSavedCart
    }

    var canEditSelection: Bool {
        hasCurrentAccountContext && directRecoverySummary == nil && !directRecoveryBusy && checkoutRequestID == nil && !checkoutResume.pending &&
            !checkoutResume.checking && !checkoutResume.starting && !checkoutResume.storageBlocked
    }

    init(
        authManager: AuthManager,
        orderService: OrderServicing = FirebaseOrderService(),
        hostedCheckoutService: HostedCheckoutServicing = FirebaseHostedCheckoutService(),
        checkoutResume: CheckoutResumeStore? = nil
    ) {
        self.authManager = authManager
        self.orderService = orderService
        self.hostedCheckoutService = hostedCheckoutService
        let resumeStore = checkoutResume ?? CheckoutResumeStore()
        self.checkoutResume = resumeStore
        self.userEmail = authManager.userSession?.email ?? ""
        self.observedUID = authManager.userSession?.id
        self.observedAuthEpoch = authManager.currentSessionIdentity
        loadingSavedCart = true
        self.items = resumeStore.activate(uid: observedUID)
        loadingSavedCart = false
        recoveryObservation = resumeStore.objectWillChange.sink { [weak self] in self?.objectWillChange.send() }

        authSessionObservation = authManager.sessionIdentityChanges.sink { [weak self] event in
            guard let self else { return }
            if self.observedUID != event.userID || self.observedAuthEpoch != event.epoch {
                self.observedUID = event.userID
                self.observedAuthEpoch = event.epoch
                self.sessionIdentity = UUID()
                self.checkoutRequestID = nil
                self.handoverContext = nil
                self.showToast = false
                self.toastMessage = ""
                self.directRecoveryBusy = false; self.directRecoverySummary = nil; self.directRecoveryRequestID = nil
                self.directRecoveryMessage = nil; self.savedDirectIntent = nil
                self.loadingSavedCart = true
                let restored = self.checkoutResume.activate(uid: event.userID)
                guard self.observedAuthEpoch == event.epoch, authManager.currentSessionIdentity == event.epoch,
                      self.observedUID == event.userID else { return }
                self.items = restored
                self.loadingSavedCart = false
            }
            self.userEmail = authManager.userSession?.email ?? ""
        }
    }

    @discardableResult
    func addItem(
        _ item: MerchandiseItem,
        size: String,
        color: String? = nil,
        quantity: Int,
        storeIsOpen: Bool
    ) -> Result<Void, MerchCartAddFailure> {
        guard canEditSelection, storeIsOpen, let uid = authManager.userSession?.id, !uid.isEmpty,
              observedUID == uid, checkoutResume.uid == uid, !loadingSavedCart,
              checkoutRequestID == nil, !needsCheckoutCartRecovery else { return .failure(.stateChanged) }
        let additionSessionIdentity = sessionIdentity
        let additionAuthEpoch = authManager.currentSessionIdentity
        let selection = MerchCartSelection(size: size, color: color, quantity: quantity)
        let updated: [CartItem]
        switch MerchCartAddition.prepare(items: items, item: item, selection: selection) {
        case .success(let next): updated = next
        case .failure(let error): return .failure(error)
        }
        do { try checkoutResume.commitCartAddition(updated, expectedUID: uid) }
        catch CheckoutResumeFailure.account { return .failure(.stateChanged) }
        catch CheckoutResumeFailure.unverified { return .failure(.stateChanged) }
        catch { return .failure(.storage) }
        guard authManager.userSession?.id == uid, observedUID == uid,
              sessionIdentity == additionSessionIdentity, authManager.currentSessionIdentity == additionAuthEpoch,
              checkoutResume.uid == uid else { return .failure(.stateChanged) }
        // commitCartAddition already saved; suppress the generic didSet persistence path.
        loadingSavedCart = true
        items = updated
        loadingSavedCart = false
        let normalizedColor = color?.trimmingCharacters(in: .whitespacesAndNewlines).takeIfNotBlank()
        let variantSummary = [size, normalizedColor, "x\(quantity)"]
            .compactMap { $0 }
            .joined(separator: " · ")
        handoverContext = CartHandoverContext(
            itemName: item.name,
            variantSummary: variantSummary
        )
        return .success(())
    }

    func removeItem(_ cartItem: CartItem) {
        guard canEditSelection else { return }
        items.removeAll { $0.id == cartItem.id }
    }

    func updateQuantity(for cartItem: CartItem, delta: Int) {
        guard canEditSelection else { return }
        guard delta != 0 else { return }
        guard let index = items.firstIndex(where: { $0.id == cartItem.id }) else {
            return
        }

        let safeDelta = min(10, max(-10, delta))
        let boundedQuantity = max(1, min(10, items[index].quantity))
        let nextQuantity = max(1, min(10, boundedQuantity + safeDelta))
        guard nextQuantity != items[index].quantity else { return }
        items[index].quantity = nextQuantity
    }

    func clearCart() {
        guard canEditSelection else { return }
        items.removeAll()
    }

    func submitCartAsOrder(
        customerName: String,
        customerEmail: String,
        whatsApp: String,
        shippingAddress: String,
        message: String,
        paymentMethod: String?,
        subtotalAmount: Double,
        shippingAmount: Double,
        taxRate: Double,
        taxAmount: Double,
        totalAmount: Double,
        isCheckoutAvailable: Bool,
    ) async -> Bool {
        guard hasCurrentAccountContext, !directRecoveryBusy else { return false }
        refreshDirectOrderRecovery()
        guard directRecoverySummary == nil else { return false }
        let authEpoch = authManager.currentSessionIdentity
        guard !needsCheckoutCartRecovery else {
            showUserToast(AppLocalized.text("cart.recovery.required", fallback: "Bitte hole zuerst deine frühere Auswahl zurück."), style: .warning)
            return false
        }
        guard checkoutRequestID == nil else { return false }
        guard let uid = authManager.userSession?.id, !uid.isEmpty else {
            showUserToast("Bitte melde dich vor der Bestellung an.", style: .error)
            return false
        }
        let requestID = UUID()
        let accountIdentity = sessionIdentity
        checkoutRequestID = requestID
        defer { if checkoutRequestID == requestID { checkoutRequestID = nil } }
        guard !items.isEmpty else {
            showUserToast("Dein Warenkorb ist leer. Füge zuerst einen Artikel hinzu.", style: .error)
            return false
        }
        guard isCheckoutAvailable || authManager.userSession?.isPlatformOwner == true else {
            showUserToast("Der Store ist gerade pausiert. Deine Auswahl bleibt gespeichert.", style: .error)
            return false
        }
        guard let email = authManager.userSession?.email else {
            showUserToast("Bitte melde dich an, damit wir die Bestellung sicher zuordnen können.", style: .error)
            return false
        }
        if hasMixedFulfillmentProviders {
            showUserToast("Bitte trenne unterschiedliche Fulfillment-Typen in zwei Bestellungen.", style: .error)
            return false
        }

        let countryCode: String
        do {
            countryCode = try ShippingService.resolveCountryCode(from: shippingAddressCountryName(from: shippingAddress))
        } catch {
            skydownDebugLog("Shipping country resolve:", error.localizedDescription)
            showUserToast(
                AppLocalized.text("checkout.notice.address", fallback: "Check the shipping country and try again."),
                style: .error
            )
            return false
        }

        let subtotal = items.reduce(0.0) { partialResult, cartItem in
            partialResult + cartItem.effectiveUnitPrice * Double(cartItem.quantity)
        }

        let shippingQuote: ShippingQuote
        do {
            shippingQuote = try ShippingService.calculateShippingPrice(
                settings: CommerceSettingsStore.shared.settings.shipping,
                countryCode: countryCode,
                items: items,
                subtotal: subtotal
            )
        } catch {
            skydownDebugLog("Shipping quote:", error.localizedDescription)
            showUserToast(
                AppLocalized.text("checkout.notice.pricing", fallback: "Shipping could not be calculated. Check your address and selection."),
                style: .error
            )
            return false
        }

        do {
            let isZeroCostOrder = subtotal + shippingQuote.price <= 0.01
            let paymentLine = isZeroCostOrder ? "" : paymentMethod?
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .takeIfNotBlank()
                .map { "Gewünschte Zahlart: \($0)\n\n" }
                ?? ""
            guard abs(subtotalAmount - subtotal) < 0.01,
                  abs(shippingAmount - shippingQuote.price) < 0.01,
                  abs(totalAmount - (subtotal + shippingQuote.price)) < 0.01 else {
                showUserToast("Die Bestellsumme hat sich geändert. Bitte kurz bestätigen und erneut fortfahren.", style: .error)
                return false
            }
            let directOrderID = try await orderService.submitOrder(
                userEmail: email,
                customerName: customerName,
                customerEmail: customerEmail,
                whatsApp: whatsApp,
                shippingAddress: shippingAddress,
                shippingAddressData: parseShippingAddressData(from: shippingAddress, countryCode: countryCode),
                shippingZone: shippingQuote.zone.rawValue,
                shippingCountryCode: countryCode,
                message: paymentLine + message,
                items: items,
                paymentMethod: paymentMethod,
                paymentStatus: "pending",
                subtotalAmount: subtotal,
                shippingAmount: shippingQuote.price,
                taxRate: taxRate,
                taxAmount: taxAmount,
                totalAmount: subtotal + shippingQuote.price,
                fulfillmentProvider: deriveFulfillmentProvider()
            )
            guard authManager.userSession?.id == uid, sessionIdentity == accountIdentity,
                  authManager.currentSessionIdentity == authEpoch else { return false }
            try checkoutResume.commitCartAddition([], expectedUID: uid)
            guard authManager.currentSessionIdentity == authEpoch else { return false }
            loadingSavedCart = true
            items.removeAll()
            loadingSavedCart = false
            try orderService.acknowledgeDirectOrder(owner: uid, orderID: directOrderID)
            showUserToast(
                isZeroCostOrder
                    ? "Bestellung ist bestätigt. Wir aktualisieren jetzt den Status."
                    : "Bestellung ist eingegangen. Wir melden uns mit dem nächsten Schritt.",
                style: .success
            )
            return true
        } catch {
            skydownDebugLog("Dev Fehler submitCartAsOrder:", error.localizedDescription)
            guard authManager.userSession?.id == uid, sessionIdentity == accountIdentity,
                  authManager.currentSessionIdentity == authEpoch else { return false }
            showUserToast(AppLocalized.text("checkout.notice.order_unknown", fallback: "The order could not be confirmed. Check your orders before placing another one."), style: .error)
            refreshDirectOrderRecovery()
            return false
        }
    }

    func startHostedCheckout(
        customerName: String,
        customerEmail: String,
        whatsApp: String,
        shippingAddress: String,
        message: String,
        paymentMethod: String,
        subtotalAmount: Double,
        shippingAmount: Double,
        taxRate: Double,
        taxAmount: Double,
        totalAmount: Double,
        isCheckoutAvailable: Bool,
        platform: String = "ios"
    ) async -> HostedCheckoutSession? {
        guard hasCurrentAccountContext, !directRecoveryBusy else { return nil }
        refreshDirectOrderRecovery()
        guard directRecoverySummary == nil else { return nil }
        let authEpoch = authManager.currentSessionIdentity
        guard !needsCheckoutCartRecovery else {
            showUserToast(AppLocalized.text("cart.recovery.required", fallback: "Bitte hole zuerst deine frühere Auswahl zurück."), style: .warning)
            return nil
        }
        guard checkoutRequestID == nil else { return nil }
        guard let uid = authManager.userSession?.id, !uid.isEmpty else {
            showUserToast("Bitte melde dich vor dem Checkout an.", style: .error)
            return nil
        }
        let requestID = UUID()
        let accountIdentity = sessionIdentity
        checkoutRequestID = requestID
        defer {
            if checkoutRequestID == requestID {
                checkoutRequestID = nil
                if authManager.currentSessionIdentity == authEpoch { checkoutResume.markStartReturned() }
            }
        }
        guard !items.isEmpty else {
            showUserToast("Dein Warenkorb ist leer. Füge zuerst einen Artikel hinzu.", style: .error)
            return nil
        }
        guard isCheckoutAvailable || authManager.userSession?.isPlatformOwner == true else {
            showUserToast("Der Store ist gerade pausiert. Deine Auswahl bleibt gespeichert.", style: .error)
            return nil
        }
        guard let email = authManager.userSession?.email else {
            showUserToast("Bitte melde dich an, damit wir die Bestellung sicher zuordnen können.", style: .error)
            return nil
        }
        if hasMixedFulfillmentProviders {
            showUserToast("Bitte trenne unterschiedliche Fulfillment-Typen in zwei Bestellungen.", style: .error)
            return nil
        }

        let countryCode: String
        do {
            countryCode = try ShippingService.resolveCountryCode(from: shippingAddressCountryName(from: shippingAddress))
        } catch {
            skydownDebugLog("Hosted checkout country resolve:", error.localizedDescription)
            showUserToast(
                AppLocalized.text("checkout.notice.address", fallback: "Check the shipping country and try again."),
                style: .error
            )
            return nil
        }

        let subtotal = items.reduce(0.0) { partialResult, cartItem in
            partialResult + cartItem.effectiveUnitPrice * Double(cartItem.quantity)
        }

        let shippingQuote: ShippingQuote
        do {
            shippingQuote = try ShippingService.calculateShippingPrice(
                settings: CommerceSettingsStore.shared.settings.shipping,
                countryCode: countryCode,
                items: items,
                subtotal: subtotal
            )
        } catch {
            skydownDebugLog("Hosted checkout shipping quote:", error.localizedDescription)
            showUserToast(
                AppLocalized.text("checkout.notice.pricing", fallback: "Shipping could not be calculated. Check your address and selection."),
                style: .error
            )
            return nil
        }

        do {
            let isZeroCostOrder = subtotal + shippingQuote.price <= 0.01
            let paymentLine = isZeroCostOrder ? "" : paymentMethod
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .takeIfNotBlank()
                .map { "Gewünschte Zahlart: \($0)\n\n" }
                ?? ""
            guard abs(subtotalAmount - subtotal) < 0.01,
                  abs(shippingAmount - shippingQuote.price) < 0.01,
                  abs(totalAmount - (subtotal + shippingQuote.price)) < 0.01 else {
                showUserToast("Die Bestellsumme hat sich geändert. Bitte kurz bestätigen und erneut fortfahren.", style: .error)
                return nil
            }

            let checkoutItems = items
            let checkoutRequestToken = try checkoutResume.reserve(checkoutItems)
            let session = try await hostedCheckoutService.startCheckout(
                userEmail: email,
                customerName: customerName,
                customerEmail: customerEmail,
                whatsApp: whatsApp,
                shippingAddress: shippingAddress,
                shippingAddressData: parseShippingAddressData(from: shippingAddress, countryCode: countryCode),
                shippingZone: shippingQuote.zone.rawValue,
                shippingCountryCode: countryCode,
                message: paymentLine + message,
                items: checkoutItems,
                paymentMethod: paymentMethod,
                subtotalAmount: subtotal,
                shippingAmount: shippingQuote.price,
                taxRate: taxRate,
                taxAmount: taxAmount,
                totalAmount: subtotal + shippingQuote.price,
                fulfillmentProvider: checkoutItems.first.map { resolvedFulfillmentProvider(for: $0) } ?? "manual",
                platform: platform,
                checkoutRequestID: checkoutRequestToken
            )
            guard authManager.userSession?.id == uid, sessionIdentity == accountIdentity,
                  authManager.currentSessionIdentity == authEpoch else { return nil }
            let attached = checkoutResume.attach(session)
            guard authManager.userSession?.id == uid, sessionIdentity == accountIdentity,
                  authManager.currentSessionIdentity == authEpoch else { return nil }
            guard attached, !checkoutResume.storageBlocked else {
                showUserToast(AppLocalized.text("checkout.notice.start_unknown", fallback: "Checkout could not be confirmed. Check your orders before starting another checkout."), style: .warning)
                return nil
            }
            items.removeAll()
            showUserToast(
                isZeroCostOrder
                    ? "Bestellung ist bestätigt. Wir aktualisieren jetzt den Status."
                    : "Sicherer Checkout ist geöffnet. Du kannst die Zahlung jetzt abschließen.",
                style: .success
            )
            return session
        } catch {
            skydownDebugLog("Dev Fehler startHostedCheckout:", error.localizedDescription)
            guard authManager.userSession?.id == uid, sessionIdentity == accountIdentity,
                  authManager.currentSessionIdentity == authEpoch else { return nil }
            if checkoutResume.pending { items.removeAll() }
            checkoutResume.markStartReturned()
            showUserToast(checkoutResume.pending
                ? AppLocalized.text("checkout.notice.start_unknown", fallback: "Checkout could not be confirmed. Check your orders before starting another checkout.")
                : AppLocalized.text("checkout.notice.start_failed", fallback: "Checkout could not start. Check your selection and try again."), style: .error)
            return nil
        }
    }

    @discardableResult
    func acceptsHostedCheckoutRedirect(_ event: HostedCheckoutRedirectEvent) -> Bool {
        hasPendingCheckoutForCurrentAccount && checkoutResume.accepts(event)
    }

    func handleHostedCheckoutRedirect(_ event: HostedCheckoutRedirectEvent) async {
        guard acceptsHostedCheckoutRedirect(event) else { return }
        await checkoutResume.refresh()
    }

    @discardableResult
    func restorePendingCheckoutCart() -> Bool {
        guard hasPendingCheckoutForCurrentAccount else { return false }
        do {
            items = try checkoutResume.restored(alongside: items)
            return true
        } catch {
            return false
        }
    }

    func showUserToast(_ message: String, style: ToastStyle) {
        toastMessage = message
        toastStyle = style
        showToast = true
    }

    private var hasMixedFulfillmentProviders: Bool {
        Set(items.map { resolvedFulfillmentProvider(for: $0) }).count > 1
    }

    private func deriveFulfillmentProvider() -> String {
        items.first.map { resolvedFulfillmentProvider(for: $0) } ?? "manual"
    }

    private func resolvedFulfillmentProvider(for item: CartItem) -> String {
        let configured = item.item.fulfillmentProvider.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if configured == "podpartner" || configured == "manual" { return configured }
        return "invalid"
    }

    private func shippingAddressCountryName(from shippingAddress: String) -> String {
        shippingAddress
            .components(separatedBy: .newlines)
            .last?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .takeIfNotBlank()
            ?? "Deutschland"
    }

    private func parseShippingAddressData(from shippingAddress: String, countryCode: String) -> ShippingAddressData {
        let lines = shippingAddress
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        let address1 = lines.first ?? ""
        let countryName = lines.last ?? "Deutschland"
        let cityLine = lines.dropLast().last ?? ""
        let postalAndCity = cityLine.split(separator: " ", maxSplits: 1).map(String.init)

        return ShippingAddressData(
            address1: address1,
            address2: lines.count > 3 ? lines[1] : "",
            city: postalAndCity.count > 1 ? postalAndCity[1] : cityLine,
            zip: postalAndCity.first ?? "",
            countryCode: countryCode,
            countryName: countryName
        )
    }
}

private extension String {
    func takeIfNotBlank() -> String? {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
