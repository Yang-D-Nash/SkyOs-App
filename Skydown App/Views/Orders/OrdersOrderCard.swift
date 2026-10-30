import SwiftUI

struct OrdersOrderCard: View {
    let order: Order
    let colorScheme: ColorScheme
    let canManageOrders: Bool
    @State private var showTechnicalDetails = false

    private var title: String {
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
        order.paymentStatus?.orderDetailValue()?.orderStatusLabel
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
        order.fulfillmentStatus?.orderDetailValue()?.orderStatusLabel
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

    private var primaryStatusLabel: String {
        if order.isCompleted { return AppLocalized.text("orders.card.completed", fallback: "Completed") }
        if let fulfillmentStatus { return fulfillmentStatus }
        if let paymentStatus { return paymentStatus }
        return AppLocalized.text("orders.card.in_progress", fallback: "In progress")
    }

    private var progressDetail: String {
        if order.isCompleted {
            return AppLocalized.text("orders.card.progress.completed", fallback: "Order completed and recorded.")
        }
        if let fulfillmentStatus {
            return String(format: AppLocalized.text("orders.card.progress.fulfillment", fallback: "Shipping status: %@."), fulfillmentStatus)
        }
        if let paymentStatus {
            return String(format: AppLocalized.text("orders.card.progress.payment", fallback: "Payment status: %@."), paymentStatus)
        }
        return AppLocalized.text("orders.card.progress.updating", fallback: "We will keep you posted on the next steps here.")
    }

    var body: some View {
        OrdersSectionCard(title: title, colorScheme: colorScheme) {
            SkydownActionGroup {
                OrdersBadge(text: primaryStatusLabel, colorScheme: colorScheme)
                OrdersBadge(
                    text: String(format: AppLocalized.text("orders.parts_count", fallback: "%d items"), totalItems),
                    colorScheme: colorScheme
                )
                if let shippingZone {
                    OrdersBadge(text: shippingZone, colorScheme: colorScheme)
                }
                Spacer()
                Text(order.timestamp, style: .date)
                    .font(.caption)
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
            }

            SkydownStatusCard(
                title: AppLocalized.text("orders.card.next_step_title", fallback: "Next step"),
                message: progressDetail, systemImage: "info.circle",
                accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme
            )

            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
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
                    OrderMetaBlock(label: "Versanddienstleister", value: ManualFulfillmentPresentation.carrierTitle(carrier), colorScheme: colorScheme)
                }
                if let updatedAt = order.fulfillmentUpdatedAt {
                    OrderMetaBlock(label: "Letzte Aktualisierung", value: updatedAt.formatted(date: .abbreviated, time: .shortened), colorScheme: colorScheme)
                }
                if let number = order.trackingNumber?.orderDetailValue() {
                    OrderMetaBlock(label: AppLocalized.text("orders.meta.tracking_number", fallback: "Tracking number"), value: number, colorScheme: colorScheme)
                    if let raw = order.trackingURL, let url = URL(string: raw),
                       url.scheme?.lowercased() == "https", url.host != nil,
                       url.user == nil, url.password == nil {
                        Link(destination: url) {
                            Label(AppLocalized.text("orders.track_shipment", fallback: "Track shipment"), systemImage: "arrow.up.right.square")
                        }
                    }
                }
                if let shippingAddress {
                    OrderMetaBlock(label: AppLocalized.text("orders.meta.address", fallback: "Address"), value: shippingAddress, colorScheme: colorScheme)
                }
            }
            .padding(12)
            .background(AppColors.secondaryBackground(for: colorScheme))
            .overlay(
                RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous)
                    .stroke(AppColors.accent(for: colorScheme).opacity(0.08), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous))

            VStack(spacing: SkydownLayout.stackSpacingPill) {
                ForEach(order.items) { item in
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                            Text(item.name)
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(AppColors.text(for: colorScheme))

                            if let size = item.size, !size.isEmpty {
                                Text(String(format: AppLocalized.text("orders.meta.size_format", fallback: "Size: %@"), size))
                                    .font(.caption)
                                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                            }

                            if let color = item.color?.orderDetailValue() {
                                Text(String(format: AppLocalized.text("orders.meta.color_format", fallback: "Color: %@"), color))
                                    .font(.caption)
                                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                            }
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: SkydownLayout.stackSpacingNano) {
                            Text("x\(item.quantity)")
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(AppColors.secondaryText(for: colorScheme))

                            if let unitPrice = item.unitPrice {
                                Text(String(format: AppLocalized.text("orders.currency.eur", fallback: "EUR %.2f"), unitPrice))
                                    .font(.caption)
                                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                            }
                        }
                    }
                    .padding(12)
                    .background(AppColors.secondaryBackground(for: colorScheme))
                    .overlay(
                        RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous)
                            .stroke(AppColors.accent(for: colorScheme).opacity(0.08), lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous))
                }
            }

            if order.subtotalAmount != nil || order.totalAmount != nil {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
                    Text(AppLocalized.text("orders.meta.order_summary", fallback: "Order total"))
                        .font(.caption.weight(.semibold))
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))

                    if let subtotalAmount = order.subtotalAmount {
                        OrderMetaBlock(
                            label: AppLocalized.text("orders.meta.subtotal", fallback: "Subtotal"),
                            value: String(format: AppLocalized.text("orders.currency.eur", fallback: "EUR %.2f"), subtotalAmount),
                            colorScheme: colorScheme
                        )
                    }
                    if let shippingAmount = order.shippingAmount {
                        OrderMetaBlock(
                            label: AppLocalized.text("orders.meta.shipping", fallback: "Shipping"),
                            value: String(format: AppLocalized.text("orders.currency.eur", fallback: "EUR %.2f"), shippingAmount),
                            colorScheme: colorScheme
                        )
                    }
                    if let taxAmount = order.taxAmount, let taxRate = order.taxRate {
                        OrderMetaBlock(
                            label: AppLocalized.text("orders.meta.tax_included", fallback: "VAT incl."),
                            value: String(format: AppLocalized.text("orders.meta.tax_detail", fallback: "EUR %.2f at %.1f%%"), taxAmount, taxRate),
                            colorScheme: colorScheme
                        )
                    }
                    if let totalAmount = order.totalAmount {
                        OrderMetaBlock(
                            label: AppLocalized.text("orders.meta.total", fallback: "Total"),
                            value: String(format: AppLocalized.text("orders.currency.eur", fallback: "EUR %.2f"), totalAmount),
                            colorScheme: colorScheme
                        )
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppColors.secondaryBackground(for: colorScheme))
                .overlay(
                    RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous)
                        .stroke(AppColors.accent(for: colorScheme).opacity(0.08), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous))
            }

            if hasTechnicalDetails {
                SkydownDisclosureSection(
                    title: AppLocalized.text("orders.details.show", fallback: "Show details"),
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
                            .stroke(AppColors.accent(for: colorScheme).opacity(0.08), lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous))
                    .padding(.top, 6)
                }
                .accessibilityHint(AppLocalized.text("orders.details.a11y_hint", fallback: "Shows more order information"))
            }

            if canManageOrders {
                if order.fulfillmentProvider == "manual", order.paymentStatus == "confirmed", let id = order.id {
                    NavigationLink {
                        ManualMerchFulfillmentEditor(orderID: id)
                    } label: {
                        Label(AppLocalized.text("orders.action.manage_fulfillment", fallback: "Manage fulfillment"), systemImage: "shippingbox")
                    }
                }
                Text(AppLocalized.text("orders.admin.protected_flow", fallback: "Payment is verified by the server. Manage fulfillment through the documented workflow; orders cannot be deleted here."))
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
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
