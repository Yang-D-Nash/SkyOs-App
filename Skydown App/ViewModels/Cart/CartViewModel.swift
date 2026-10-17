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
    private var loadingSavedCart = false
    private var sessionIdentity = UUID()
    private var observedUID: String?
    private var checkoutRequestID: UUID?

    var hasPendingCheckoutForCurrentAccount: Bool {
        guard let uid = authManager.userSession?.id else { return false }
        return checkoutResume.uid == uid && checkoutResume.pending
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
        loadingSavedCart = true
        self.items = resumeStore.activate(uid: observedUID)
        loadingSavedCart = false
        recoveryObservation = resumeStore.objectWillChange.sink { [weak self] in self?.objectWillChange.send() }

        Task { [weak self] in
            for await user in authManager.$userSession.values {
                if self?.observedUID != user?.id {
                    self?.observedUID = user?.id
                    self?.sessionIdentity = UUID()
                    if let self {
                        self.loadingSavedCart = true
                        self.items = self.checkoutResume.activate(uid: user?.id)
                        self.loadingSavedCart = false
                    }
                }
                self?.userEmail = user?.email ?? ""
            }
        }
    }

    @discardableResult
    func addItem(
        _ item: MerchandiseItem,
        size: String,
        color: String? = nil,
        quantity: Int,
        resolvedVariant: MerchandiseVariant? = nil
    ) -> Bool {
        guard checkoutRequestID == nil else {
            showUserToast("Bitte warte, bis die laufende Bestellung beantwortet wurde.", style: .info)
            return false
        }
        guard (1...10).contains(quantity) else {
            showUserToast("Bitte wähle zwischen 1 und 10 Stück je Variante.", style: .error)
            return false
        }
        let normalizedColor = color?.trimmingCharacters(in: .whitespacesAndNewlines).takeIfNotBlank()
        if let index = items.firstIndex(where: {
            $0.item.id == item.id &&
            $0.catalogVariantId == resolvedVariant?.id &&
            $0.size == size &&
            $0.color?.lowercased() == normalizedColor?.lowercased()
        }) {
            guard items[index].quantity <= 10 - quantity else {
                showUserToast("Maximal 10 Stück je Variante. Deine bisherige Auswahl bleibt unverändert.", style: .info)
                return false
            }
            items[index].quantity += quantity
        } else {
            guard items.count < 100 else {
                showUserToast("Maximal 100 Varianten im Warenkorb. Bitte prüfe zuerst deine Auswahl.", style: .info)
                return false
            }
            items.append(
                CartItem(
                    item: item,
                    size: size,
                    color: normalizedColor,
                    quantity: quantity,
                    shopifyVariantId: resolvedVariant?.shopifyVariantId,
                    sku: resolvedVariant?.sku,
                    unitPrice: resolvedVariant?.price,
                    catalogVariantId: resolvedVariant?.id
                )
            )
        }
        let colorSuffix = normalizedColor.map { " / \($0)" } ?? ""
        let variantSummary = [size, normalizedColor, "x\(quantity)"]
            .compactMap { $0 }
            .joined(separator: " · ")
        handoverContext = CartHandoverContext(
            itemName: item.name,
            variantSummary: variantSummary
        )
        showUserToast("\(item.name) \(size)\(colorSuffix) x\(quantity) in Warenkorb gelegt", style: .success)
        return true
    }

    func removeItem(_ cartItem: CartItem) {
        guard checkoutRequestID == nil else { return }
        items.removeAll { $0.id == cartItem.id }
    }

    func updateQuantity(for cartItem: CartItem, delta: Int) {
        guard checkoutRequestID == nil else { return }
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
        guard checkoutRequestID == nil else { return }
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
            showUserToast("Dein Warenkorb ist leer. Fuege zuerst einen Artikel hinzu.", style: .error)
            return false
        }
        guard isCheckoutAvailable || authManager.userSession?.isPlatformOwner == true else {
            showUserToast("Der Store ist gerade pausiert. Deine Auswahl bleibt gespeichert.", style: .error)
            return false
        }
        guard let email = authManager.userSession?.email else {
            showUserToast("Bitte melde dich an, damit wir die Bestellung sicher zuordnen koennen.", style: .error)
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
                "Das Lieferland ist noch unklar. Bitte pruefe kurz die Adresse.",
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
                "Versand ist gerade noch nicht eindeutig. Bitte pruefe Adresse oder Auswahl.",
                style: .error
            )
            return false
        }

        do {
            let isZeroCostOrder = subtotal + shippingQuote.price <= 0.01
            let paymentLine = isZeroCostOrder ? "" : paymentMethod?
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .takeIfNotBlank()
                .map { "Gewuenschte Zahlart: \($0)\n\n" }
                ?? ""
            guard abs(subtotalAmount - subtotal) < 0.01,
                  abs(shippingAmount - shippingQuote.price) < 0.01,
                  abs(totalAmount - (subtotal + shippingQuote.price)) < 0.01 else {
                showUserToast("Die Bestellsumme hat sich geaendert. Bitte kurz bestaetigen und erneut fortfahren.", style: .error)
                return false
            }
            _ = try await orderService.submitOrder(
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
            guard authManager.userSession?.id == uid, sessionIdentity == accountIdentity else { return false }
            items.removeAll()
            showUserToast(
                isZeroCostOrder
                    ? "Bestellung ist bestaetigt. Wir aktualisieren jetzt den Status."
                    : "Bestellung ist eingegangen. Wir melden uns mit dem naechsten Schritt.",
                style: .success
            )
            return true
        } catch {
            skydownDebugLog("Dev Fehler submitCartAsOrder:", error.localizedDescription)
            guard authManager.userSession?.id == uid, sessionIdentity == accountIdentity else { return false }
            showUserToast("Absenden war gerade nicht moeglich. Bitte in einem Moment erneut versuchen.", style: .error)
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
        defer { if checkoutRequestID == requestID { checkoutRequestID = nil } }
        guard !items.isEmpty else {
            showUserToast("Dein Warenkorb ist leer. Fuege zuerst einen Artikel hinzu.", style: .error)
            return nil
        }
        guard isCheckoutAvailable || authManager.userSession?.isPlatformOwner == true else {
            showUserToast("Der Store ist gerade pausiert. Deine Auswahl bleibt gespeichert.", style: .error)
            return nil
        }
        guard let email = authManager.userSession?.email else {
            showUserToast("Bitte melde dich an, damit wir die Bestellung sicher zuordnen koennen.", style: .error)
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
                "Das Lieferland ist noch unklar. Bitte pruefe kurz die Adresse.",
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
                "Versand ist gerade noch nicht eindeutig. Bitte pruefe Adresse oder Auswahl.",
                style: .error
            )
            return nil
        }

        do {
            let isZeroCostOrder = subtotal + shippingQuote.price <= 0.01
            let paymentLine = isZeroCostOrder ? "" : paymentMethod
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .takeIfNotBlank()
                .map { "Gewuenschte Zahlart: \($0)\n\n" }
                ?? ""
            guard abs(subtotalAmount - subtotal) < 0.01,
                  abs(shippingAmount - shippingQuote.price) < 0.01,
                  abs(totalAmount - (subtotal + shippingQuote.price)) < 0.01 else {
                showUserToast("Die Bestellsumme hat sich geaendert. Bitte kurz bestaetigen und erneut fortfahren.", style: .error)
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
            guard authManager.userSession?.id == uid, sessionIdentity == accountIdentity else { return nil }
            checkoutResume.attach(session)
            items.removeAll()
            guard !checkoutResume.storageBlocked else {
                showUserToast("Der Checkout wurde vorbereitet, konnte aber nicht dauerhaft zugeordnet werden. Bitte zuerst deine Bestellungen prüfen.", style: .warning)
                return nil
            }
            showUserToast(
                isZeroCostOrder
                    ? "Bestellung ist bestaetigt. Wir aktualisieren jetzt den Status."
                    : "Sicherer Checkout ist geoeffnet. Du kannst die Zahlung jetzt abschliessen.",
                style: .success
            )
            return session
        } catch {
            skydownDebugLog("Dev Fehler startHostedCheckout:", error.localizedDescription)
            guard authManager.userSession?.id == uid, sessionIdentity == accountIdentity else { return nil }
            if checkoutResume.pending { items.removeAll() }
            checkoutResume.markStartReturned()
            showUserToast(checkoutResume.pending
                ? "Der Ausgang der Checkout-Anfrage ist unklar. Bitte zuerst deine Bestellungen prüfen. Deine Auswahl bleibt gespeichert."
                : "Checkout startet gerade nicht. Bitte in einem Moment erneut versuchen.", style: .error)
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
