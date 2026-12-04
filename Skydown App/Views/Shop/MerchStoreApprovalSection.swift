import SwiftUI

/// Explicit operator acknowledgement, never automatic evidence of checkout acceptance.
struct MerchStoreApprovalSection: View {
    let onConfirm: () -> Void
    @State private var costsReviewed = false
    @State private var deliveryReviewed = false
    @State private var paymentReviewed = false
    @State private var confirmsSave = false

    var body: some View {
        DisclosureGroup("Freigabe vor dem Öffnen") {
            VStack(alignment: .leading, spacing: 12) {
                Toggle("Preise, Kostenpuffer und Versandansätze geprüft", isOn: $costsReviewed)
                Toggle("Ich bestelle nach Zahlung manuell und sichere Lieferung innerhalb von 6 Wochen zu", isOn: $deliveryReviewed)
                Toggle("Zahlungs- und Bestellablauf selbst geprüft", isOn: $paymentReviewed)
                Button("Eigene Prüfung bestätigen") { confirmsSave = true }
                    .disabled(!costsReviewed || !deliveryReviewed || !paymentReviewed)
                Text("Kein eigener Lagerbestand erforderlich: Produktion wird nach bestätigter Zahlung manuell bei PODpartner bestellt. Speichert deine Bestätigung, öffnet den Shop aber nicht automatisch.")
                    .font(.inter(.caption)).foregroundStyle(.secondary)
            }
            .padding(.vertical, 8)
        }
        .confirmationDialog("Prüfung verbindlich bestätigen?", isPresented: $confirmsSave, titleVisibility: .visible) {
            Button("Eigene Prüfung speichern") {
                guard costsReviewed && deliveryReviewed && paymentReviewed else { return }
                onConfirm()
            }
            Button("Abbrechen", role: .cancel) {}
        } message: {
            Text("Bestätige nur tatsächlich geprüfte Kosten, Lieferfähigkeit und Zahlungsabläufe. Der Hauptschalter bleibt unverändert.")
        }
    }
}
