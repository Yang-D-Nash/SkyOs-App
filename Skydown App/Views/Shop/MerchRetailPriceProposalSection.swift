import SwiftUI

struct MerchRetailPriceProposalSection: View {
    let proposal: MerchRetailPriceProposal
    let variantCount: Int
    let onApply: () -> Void
    @State private var confirmsReplacement = false

    private var formattedPrice: String {
        (Decimal(proposal.grossMinor) / 100).formatted(.currency(code: proposal.currency))
    }

    var body: some View {
        Section("Preisvorschlag · Kollektion") {
            LabeledContent("Artikelpreis inkl. MwSt.", value: formattedPrice)
            Text(proposal.isOwnerApproved ? "Preis vom Owner bestätigt." : "Neuer Planungsvorschlag – Kostenbasis und Varianten noch prüfen.")
                .font(.inter(.caption)).foregroundStyle(proposal.isOwnerApproved ? Color.secondary : Color.orange)
            Text("Preisstaffel vom \(proposal.plannedOn). Versand wird im Checkout separat berechnet. Dieser Vorschlag ändert keine Versandtarife.")
                .font(.inter(.caption)).foregroundStyle(.secondary)
            Button("Preis auf Piece und \(variantCount) Varianten übernehmen") {
                confirmsReplacement = true
            }
            Text("Ersetzt die bisherigen Preise im geöffneten Entwurf. Einkaufskosten, Mindest-Deckungsbeitrag und Verfügbarkeit bleiben unverändert. Anschließend oben speichern. Keine bestätigte Gewinnkalkulation oder Verkaufsfreigabe.")
                .font(.inter(.caption)).foregroundStyle(.secondary)
        }
        .confirmationDialog("Entwurfspreise ersetzen?", isPresented: $confirmsReplacement, titleVisibility: .visible) {
            Button("\(formattedPrice) auf alle übernehmen") { onApply() }
            Button("Abbrechen", role: .cancel) {}
        } message: {
            Text("Basispreis und alle \(variantCount) Variantenpreise werden durch denselben EUR-Bruttopreis ersetzt. Größenaufschläge werden dabei überschrieben. Erst Speichern schreibt die Änderung in den Katalog.")
        }
    }
}
