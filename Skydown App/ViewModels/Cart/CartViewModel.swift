//
//  cartViewModel.swift
//  Skydown App
//
//  Created by Yang D. Nash on 19.08.25.
//

import Foundation

@MainActor
class CartViewModel: ObservableObject {
    struct CartHandoverContext: Equatable {
        let itemName: String
        let variantSummary: String
    }

    @Published var items: [CartItem] = []
    @Published var userEmail: String = ""
    @Published var handoverContext: CartHandoverContext?
    @Published private(set) var needsCheckoutCartRecovery = false

    @Published var toastMessage = ""
    @Published var showToast = false
    @Published var toastStyle: ToastStyle = .success

    private let authManager: AuthManager
    private let orderService: OrderServicing
    private let hostedCheckoutService: HostedCheckoutServicing
    private var pendingHostedCheckoutItems: [CartItem]?
    private var pendingCheckoutUID: String?
    private var pendingReturnContext: HostedCheckoutReturnContext?
    private var sessionIdentity = UUID()
    private var observedUID: String?
    private var checkoutRequestID: UUID?

    var hasPendingCheckoutForCurrentAccount: Bool {
        guard let uid = authManager.userSession?.id else { return false }
        return pendingCheckoutUID == uid && pendingHostedCheckoutItems != nil
    }

    init(
        authManager: AuthManager,
        orderService: OrderServicing = FirebaseOrderService(),
        hostedCheckoutService: HostedCheckoutServicing = FirebaseHostedCheckoutService()
    ) {
        self.authManager = authManager
        self.orderService = orderService
        self.hostedCheckoutService = hostedCheckoutService
        self.userEmail = authManager.userSession?.email ?? ""
        self.observedUID = authManager.userSession?.id

        Task { [weak self] in
            for await user in authManager.$userSession.values {
                if self?.observedUID != user?.id {
                    self?.observedUID = user?.id
                    self?.sessionIdentity = UUID()
                    self?.pendingHostedCheckoutItems = nil
                    self?.pendingCheckoutUID = nil
                    self?.pendingReturnContext = nil
                    self?.needsCheckoutCartRecovery = false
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
                items: items,
                paymentMethod: paymentMethod,
                subtotalAmount: subtotal,
                shippingAmount: shippingQuote.price,
                taxRate: taxRate,
                taxAmount: taxAmount,
                totalAmount: subtotal + shippingQuote.price,
                fulfillmentProvider: deriveFulfillmentProvider(),
                platform: platform
            )
            guard authManager.userSession?.id == uid, sessionIdentity == accountIdentity else { return nil }
            pendingHostedCheckoutItems = items
            pendingCheckoutUID = uid
            pendingReturnContext = HostedCheckoutReturnContext(orderID: session.orderID, sessionID: session.sessionID)
            needsCheckoutCartRecovery = false
            items.removeAll()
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
            showUserToast("Checkout startet gerade nicht. Bitte in einem Moment erneut versuchen.", style: .error)
            return nil
        }
    }

    @discardableResult
    func acceptsHostedCheckoutRedirect(_ event: HostedCheckoutRedirectEvent) -> Bool {
        hasPendingCheckoutForCurrentAccount && pendingReturnContext?.accepts(event) == true
    }

    @discardableResult
    func handleHostedCheckoutRedirect(_ event: HostedCheckoutRedirectEvent) -> Bool {
        guard acceptsHostedCheckoutRedirect(event) else { return false }
        if event.status == .cancel { return restorePendingCheckoutCart() }
        clearPendingCheckout()
        return false
    }

    @discardableResult
    func restorePendingCheckoutCart() -> Bool {
        guard hasPendingCheckoutForCurrentAccount, let pendingHostedCheckoutItems else { return false }
        do {
            let recovered = try CartCheckoutRecovery.restore(pending: pendingHostedCheckoutItems, alongside: items)
            items = recovered
            clearPendingCheckout()
            return true
        } catch {
            needsCheckoutCartRecovery = true
            return false
        }
    }

    private func clearPendingCheckout() {
        pendingHostedCheckoutItems = nil
        pendingCheckoutUID = nil
        pendingReturnContext = nil
        needsCheckoutCartRecovery = false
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
