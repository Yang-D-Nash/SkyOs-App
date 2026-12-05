import SwiftUI

/// Owner-only listing presentation; does not load costs or mutate an order.
struct ManualMerchOrderCard: View {
    let entry: ManualMerchOrderEntry
    let colorScheme: ColorScheme
    @State private var isExpanded = false

    var body: some View {
        SkydownDisclosureSection(
            title: entry.customer.isEmpty ? "Bestellung" : entry.customer,
            systemImage: "shippingbox",
            colorScheme: colorScheme,
            isExpanded: $isExpanded,
            summary: "\(entry.payment == "confirmed" ? "Zahlung bestätigt · Details prüfen" : "Zahlung offen / prüfen") · \(entry.fulfillmentLabel)"
        ) {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                Text(entry.id).font(.inter(.caption).monospaced()).textSelection(.enabled)
                Text(entry.address.isEmpty ? "Lieferadresse fehlt – nicht beim Lieferanten bestellen." : entry.address)
                    .font(.inter(.body))
                    .textSelection(.enabled)
                ForEach(Array(entry.items.enumerated()), id: \.offset) { _, item in
                    Text(item).font(.inter(.body)).textSelection(.enabled)
                }
                LabeledContent(AppLocalized.text("orders.scene.payment", fallback: "Zahlung"), value: entry.payment)
                LabeledContent(AppLocalized.text("shop.manual_merch_order_card.fulfillment", fallback: "Abwicklung"), value: entry.provider)
                LabeledContent(AppLocalized.text("shop.manual_merch_order_card.delivery_status", fallback: "Lieferstatus"), value: entry.fulfillmentLabel)
                if entry.provider == "manual", entry.payment == "confirmed" {
                    NavigationLink {
                        ManualMerchFulfillmentEditor(orderID: entry.id)
                    } label: {
                        Label(AppLocalized.text("shop.manual_merch_order_card.manage_fulfillment_and_actual", fallback: "Abwicklung und Ist-Kosten pflegen"), systemImage: "square.and.pencil")
                            .font(.inter(.subheadline).weight(.semibold))
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(minHeight: SkydownLayout.minimumTouchTarget)
                    }
                }
                SkydownStatusCard(
                    title: entry.payment == "confirmed" ? "Vor Produktion abgleichen" : "Nicht zur Produktion freigeben",
                    message: entry.payment == "confirmed"
                        ? "Zahlungssnapshot bestätigt. Vor einer manuellen Bestellung Erstattungen, Adresse, Variante und bereits erfolgte Lieferantenübergabe abgleichen."
                        : "Zahlung nicht bestätigt. Diese Ansicht kann keine Zahlung bestätigen.",
                    systemImage: entry.payment == "confirmed" ? "info.circle" : "hand.raised",
                    accent: entry.payment == "confirmed" ? AppColors.accent(for: colorScheme) : AppColors.error(for: colorScheme),
                    colorScheme: colorScheme
                )
            }
        }
    }
}

#Preview("Order states") {
    NavigationStack {
        ScrollView {
            ForEach(["confirmed", "pending"], id: \.self) { payment in
                ManualMerchOrderCard(
                    entry: ManualMerchOrderEntry(id: payment, customer: "Example customer", address: "Example address", items: ["Piece · M · 1"], payment: payment, provider: "manual", fulfillment: "unknown"),
                    colorScheme: .light
                )
            }
        }
        .padding()
    }
}
