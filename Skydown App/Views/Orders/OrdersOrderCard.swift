import SwiftUI

struct OrdersOrderCard: View {
    let order: Order
    let colorScheme: ColorScheme
    let canManageOrders: Bool
    @Binding var isExpanded: Bool
    @State private var showTechnicalDetails = false

    private var title: String {
        if !canManageOrders, let first = order.items.first?.name, !first.isEmpty { return first }
        if let customerName = order.customerName, !customerName.isEmpty {
            return customerName
        }
        return order.userEmail
    }

    private var contactEmail: String {
        if let customerEmail = order.customerEmail, !customerEmail.isEmpty {
            return customerEmail
        }
        return order.userEmail
    }

    private var whatsApp: String? {
        guard let whatsApp = order.whatsApp, !whatsApp.isEmpty else { return nil }
        return whatsApp
    }

    private var shippingAddress: String? {
        guard let shippingAddress = order.shippingAddress, !shippingAddress.isEmpty else { return nil }
        return shippingAddress
    }

    private var message: String? {
        guard let message = order.message, !message.isEmpty else { return nil }
        return message
    }

    private var paymentMethod: String? {
        guard let paymentMethod = order.paymentMethod, !paymentMethod.isEmpty else { return nil }
        return paymentMethod
    }

    private var paymentProvider: String? {
        order.paymentProvider?.orderDetailValue()
    }

    private var paymentStatus: String? {
        order.paymentStatus?.orderDetailValue()?.orderStatusLabel(technicalFallback: canManageOrders)
    }

    private var paymentReference: String? {
        order.paymentReference?.orderDetailValue()
    }

    private var shippingZone: String? {
        order.shippingZone?.orderDetailValue()
    }

    private var fulfillmentProvider: String? {
        order.fulfillmentProvider?.orderDetailValue()
    }

    private var fulfillmentStatus: String? {
        order.fulfillmentStatus?.orderDetailValue()?.orderStatusLabel(technicalFallback: canManageOrders)
    }

    private var shopifyOrderName: String? {
        order.shopifyOrderName?.orderDetailValue()
    }

    private var shopifyOrderId: String? {
        order.shopifyOrderId?.orderDetailValue()
    }

    private var shopifySyncStatus: String? {
        order.shopifySyncStatus?.orderDetailValue()?.orderStatusLabel
    }

    private var stripeCheckoutStatus: String? {
        order.stripeCheckoutStatus?.orderDetailValue()?.orderStatusLabel
    }

    private var stripeCheckoutSessionId: String? {
        order.stripeCheckoutSessionId?.orderDetailValue()
    }

    private var stripePaymentIntentId: String? {
        order.stripePaymentIntentId?.orderDetailValue()
    }

    private var totalItems: Int {
        order.items.reduce(0) { partialResult, item in
            partialResult + item.quantity
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingComfortable) {
            OrdersOrderSummary(title: title, date: order.timestamp, total: order.totalAmount,
                quantity: totalItems, completed: order.isCompleted, payment: paymentStatus,
                shipping: fulfillmentStatus, colorScheme: colorScheme)
            if order.trackingNumber?.orderDetailValue() != nil, let raw = order.trackingURL, let url = URL(string: raw),
               url.scheme?.lowercased() == "https", url.host != nil, url.user == nil, url.password == nil {
                Link(destination: url) {
                    Label(AppLocalized.text("orders.scene.track", fallback: "Track shipment"), systemImage: "arrow.up.right.square")
                        .font(AppTypography.buttonLabel).frame(maxWidth: .infinity, minHeight: SkydownActionTokens.minimumTarget)
                }
                .tint(AppColors.accent(for: colorScheme))
                .buttonStyle(SkydownTactileButtonStyle()).accessibilityIdentifier("orders.card.tracking")
            }
            if canManageOrders, order.fulfillmentProvider == "manual", order.paymentStatus == "confirmed",
               let id = order.id, !id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                NavigationLink {
                    ManualMerchFulfillmentEditor(orderID: id)
                } label: {
                    Label(AppLocalized.text("orders.scene.manage", fallback: "Manage shipping"), systemImage: "shippingbox")
                        .font(AppTypography.primaryAction)
                        .frame(maxWidth: .infinity, minHeight: SkydownActionTokens.minimumTarget)
                }
                .accessibilityIdentifier("orders.card.manage")
            }
            SkydownDisclosureSection(title: AppLocalized.text("orders.scene.details", fallback: "Order details"),
                systemImage: "list.bullet.rectangle", colorScheme: colorScheme, isExpanded: $isExpanded) {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingComfortable) {
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                        if let reference = order.id?.orderDetailValue() {
                            OrderMetaBlock(label: AppLocalized.text("orders.scene.reference", fallback: "Order reference"), value: reference, colorScheme: colorScheme)
                        }
                        if let name = order.customerName?.orderDetailValue() {
                            OrderMetaBlock(label: AppLocalized.text("orders.scene.customer", fallback: "Ordered by"), value: name, colorScheme: colorScheme)
                        }
                        if let shippingZone {
                            OrderMetaBlock(label: AppLocalized.text("orders.scene.shipping_zone", fallback: "Shipping zone"), value: shippingZone, colorScheme: colorScheme)
                        }
                        OrderMetaBlock(label: AppLocalized.text("orders.meta.contact", fallback: "Contact"), value: contactEmail, colorScheme: colorScheme)
                        if let paymentMethod {
                            OrderMetaBlock(label: AppLocalized.text("orders.meta.payment_method", fallback: "Payment method"), value: paymentMethod, colorScheme: colorScheme)
                        }
                        if let paymentStatus {
                            OrderMetaBlock(label: AppLocalized.text("orders.meta.payment_status", fallback: "Payment status"), value: paymentStatus, colorScheme: colorScheme)
                        }
                        if let fulfillmentStatus {
                            OrderMetaBlock(label: AppLocalized.text("orders.meta.fulfillment_status", fallback: "Shipping status"), value: fulfillmentStatus, colorScheme: colorScheme)
                        }
                        if let carrier = order.shippingCarrier, !carrier.isEmpty {
                            OrderMetaBlock(label: AppLocalized.text("orders.scene.carrier", fallback: "Carrier"), value: ManualFulfillmentPresentation.carrierTitle(carrier), colorScheme: colorScheme)
                        }
                        if let updatedAt = order.fulfillmentUpdatedAt {
                            OrderMetaBlock(label: AppLocalized.text("orders.scene.updated", fallback: "Last update"), value: updatedAt.formatted(date: .abbreviated, time: .shortened), colorScheme: colorScheme)
                        }
                        if let number = order.trackingNumber?.orderDetailValue() {
                            OrderMetaBlock(label: AppLocalized.text("orders.meta.tracking_number", fallback: "Tracking number"), value: number, colorScheme: colorScheme)

                        }
                        if let shippingAddress {
                            OrderMetaBlock(label: AppLocalized.text("orders.meta.address", fallback: "Address"), value: shippingAddress, colorScheme: colorScheme)
                        }
                    }
                    .padding(12)
                    .background(AppColors.secondaryBackground(for: colorScheme))
                    .overlay(
                        RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous)
                            .stroke(AppColors.hairline(for: colorScheme), lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous))

                    OrdersItemList(items: order.items, colorScheme: colorScheme)


                    if order.subtotalAmount != nil || order.shippingAmount != nil || order.taxAmount != nil || order.totalAmount != nil {
                        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
                            Text(AppLocalized.text("orders.meta.order_summary", fallback: "Order total"))
                                .font(.inter(.caption).weight(.semibold))
                                .foregroundColor(AppColors.secondaryText(for: colorScheme))

                            if let subtotalAmount = order.subtotalAmount {
                                OrderMetaBlock(
                                    label: AppLocalized.text("orders.meta.subtotal", fallback: "Subtotal"),
                                    value: subtotalAmount.formatted(.currency(code: "EUR")),
                                    colorScheme: colorScheme
                                )
                            }
                            if let shippingAmount = order.shippingAmount {
                                OrderMetaBlock(
                                    label: AppLocalized.text("orders.meta.shipping", fallback: "Shipping"),
                                    value: shippingAmount.formatted(.currency(code: "EUR")),
                                    colorScheme: colorScheme
                                )
                            }
                            if let taxAmount = order.taxAmount, let taxRate = order.taxRate {
                                OrderMetaBlock(
                                    label: AppLocalized.text("orders.meta.tax_included", fallback: "VAT incl."),
                                    value: taxAmount.formatted(.currency(code: "EUR")) + " · " + taxRate.formatted(.number) + "%",
                                    colorScheme: colorScheme
                                )
                            }
                            if let totalAmount = order.totalAmount {
                                OrderMetaBlock(
                                    label: AppLocalized.text("orders.meta.total", fallback: "Total"),
                                    value: totalAmount.formatted(.currency(code: "EUR")),
                                    colorScheme: colorScheme
                                )
                            }
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(AppColors.secondaryBackground(for: colorScheme))
                        .overlay(
                            RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous)
                                .stroke(AppColors.hairline(for: colorScheme), lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous))
                    }

                    if hasTechnicalDetails {
                        SkydownDisclosureSection(
                            title: AppLocalized.text("orders.scene.references", fallback: "References and more information"),
                            systemImage: "doc.text", colorScheme: colorScheme,
                            isExpanded: $showTechnicalDetails
                        ) {
                            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                                if let paymentProvider {
                                    OrderMetaBlock(label: AppLocalized.text("orders.meta.payment_provider", fallback: "Payment provider"), value: paymentProvider, colorScheme: colorScheme)
                                }
                                if let paymentReference {
                                    OrderMetaBlock(label: AppLocalized.text("orders.meta.payment_reference", fallback: "Payment reference"), value: paymentReference, colorScheme: colorScheme)
                                }
                                if let fulfillmentProvider {
                                    OrderMetaBlock(label: AppLocalized.text("orders.meta.fulfillment_provider", fallback: "Carrier"), value: fulfillmentProvider, colorScheme: colorScheme)
                                }
                                if let shopifyOrderName {
                                    OrderMetaBlock(label: AppLocalized.text("orders.meta.shop_order_name", fallback: "Shop order no."), value: shopifyOrderName, colorScheme: colorScheme)
                                }
                                if let shopifyOrderId {
                                    OrderMetaBlock(label: AppLocalized.text("orders.meta.shop_reference", fallback: "Shop reference"), value: shopifyOrderId, colorScheme: colorScheme)
                                }
                                if let shopifySyncStatus {
                                    OrderMetaBlock(label: AppLocalized.text("orders.meta.shop_sync", fallback: "Shop sync"), value: shopifySyncStatus, colorScheme: colorScheme)
                                }
                                if let stripeCheckoutStatus {
                                    OrderMetaBlock(label: AppLocalized.text("orders.meta.checkout_status", fallback: "Checkout status"), value: stripeCheckoutStatus, colorScheme: colorScheme)
                                }
                                if let stripeCheckoutSessionId {
                                    OrderMetaBlock(label: AppLocalized.text("orders.meta.checkout_reference", fallback: "Checkout reference"), value: stripeCheckoutSessionId, colorScheme: colorScheme)
                                }
                                if let stripePaymentIntentId {
                                    OrderMetaBlock(label: AppLocalized.text("orders.meta.payment_intent_ref", fallback: "Payment intent"), value: stripePaymentIntentId, colorScheme: colorScheme)
                                }
                                if let whatsApp {
                                    OrderMetaBlock(label: AppLocalized.text("orders.meta.whatsapp", fallback: "WhatsApp"), value: whatsApp, colorScheme: colorScheme)
                                }
                                if order.userEmail != contactEmail {
                                    OrderMetaBlock(label: AppLocalized.text("orders.meta.account_email", fallback: "Account email"), value: order.userEmail, colorScheme: colorScheme)
                                }
                                if let message {
                                    OrderMetaBlock(label: AppLocalized.text("orders.meta.message", fallback: "Message"), value: message, colorScheme: colorScheme)
                                }
                            }
                            .padding(12)
                            .background(AppColors.secondaryBackground(for: colorScheme))
                            .overlay(
                                RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous)
                                    .stroke(AppColors.hairline(for: colorScheme), lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous))
                            .padding(.top, 6)
                        }
                        .accessibilityHint(AppLocalized.text("orders.details.a11y_hint", fallback: "Shows more order information"))
                    }
                }
            }
            if canManageOrders {
                Text(AppLocalized.text("orders.admin.protected_flow", fallback: "Payment is verified by the server. Manage fulfillment through the documented workflow; orders cannot be deleted here."))
                    .font(.inter(.caption)).foregroundStyle(.secondary)
            }
        }
        .padding(16).skydownPanelSurface(colorScheme: colorScheme, appearance: .quiet)
        .accessibilityIdentifier("orders.card")
    }

    private var hasTechnicalDetails: Bool {
        paymentProvider != nil ||
            paymentReference != nil ||
            fulfillmentProvider != nil ||
            shopifyOrderName != nil ||
            shopifyOrderId != nil ||
            shopifySyncStatus != nil ||
            stripeCheckoutStatus != nil ||
            stripeCheckoutSessionId != nil ||
            stripePaymentIntentId != nil ||
            whatsApp != nil ||
            order.userEmail != contactEmail ||
            message != nil
    }
}
