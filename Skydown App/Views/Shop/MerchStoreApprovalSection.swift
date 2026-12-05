import SwiftUI

/// Explicit operator acknowledgement, never automatic evidence of checkout acceptance.
struct MerchStoreApprovalSection: View {
    let onConfirm: () -> Void
    @State private var costsReviewed = false
    @State private var deliveryReviewed = false
    @State private var paymentReviewed = false
    @State private var confirmsSave = false

    var body: some View {
        DisclosureGroup(AppLocalized.text("shop.merch_store_approval_section.approval_before_opening", fallback: "Freigabe vor dem Öffnen")) {
            VStack(alignment: .leading, spacing: 12) {
                Toggle(AppLocalized.text("shop.merch_store_approval_section.prices_cost_buffer_and", fallback: "Preise, Kostenpuffer und Versandansätze geprüft"), isOn: $costsReviewed)
                Toggle(AppLocalized.text("shop.merch_store_approval_section.i_order_manually_after", fallback: "Ich bestelle nach Zahlung manuell und sichere Lieferung innerhalb von 6 Wochen zu"), isOn: $deliveryReviewed)
                Toggle(AppLocalized.text("shop.merch_store_approval_section.payment_and_order_flow", fallback: "Zahlungs- und Bestellablauf selbst geprüft"), isOn: $paymentReviewed)
                Button(AppLocalized.text("shop.merch_store_approval_section.confirm_own_review", fallback: "Eigene Prüfung bestätigen")) { confirmsSave = true }
                    .disabled(!costsReviewed || !deliveryReviewed || !paymentReviewed)
                Text(AppLocalized.text("shop.merch_store_approval_section.no_own_stock_required", fallback: "Kein eigener Lagerbestand erforderlich: Produktion wird nach bestätigter Zahlung manuell bei PODpartner bestellt. Speichert deine Bestätigung, öffnet den Shop aber nicht automatisch."))
                    .font(.inter(.caption)).foregroundStyle(.secondary)
            }
            .padding(.vertical, 8)
        }
        .confirmationDialog(AppLocalized.text("shop.merch_store_approval_section.confirm_review_as_binding", fallback: "Prüfung verbindlich bestätigen?"), isPresented: $confirmsSave, titleVisibility: .visible) {
            Button(AppLocalized.text("shop.merch_store_approval_section.save_own_review", fallback: "Eigene Prüfung speichern")) {
                guard costsReviewed && deliveryReviewed && paymentReviewed else { return }
                onConfirm()
            }
            Button(AppLocalized.text("common.cancel", fallback: "Abbrechen"), role: .cancel) {}
        } message: {
            Text(AppLocalized.text("shop.merch_store_approval_section.only_confirm_costs_deliverability", fallback: "Bestätige nur tatsächlich geprüfte Kosten, Lieferfähigkeit und Zahlungsabläufe. Der Hauptschalter bleibt unverändert."))
        }
    }
}
